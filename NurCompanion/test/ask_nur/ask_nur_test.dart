import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_companion/screens/ask_nur_screen.dart';
import 'package:nur_companion/services/ask_nur_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String answerText =
    'No verse or hadith mentions smoking by name, but the sources forbid harming yourself '
    'and everything that intoxicates [1][2]. Many scholars therefore consider smoking forbidden.';

Map<String, dynamic> okJson() => {
  'status': 'ok',
  'question': 'Is smoking haram?',
  'answer': answerText,
  'sources': [
    {
      'number': 1,
      'id': 'quran:2:195',
      'kind': 'quran',
      'citation': 'Quran 2:195 (Al-Baqarah)',
      'grade': null,
      'text':
          'And do not throw yourselves with your own hands into destruction.',
      'foundIn': 'UmmahAPI Quran',
      'url': 'https://quran.com/2/195',
      'urlLabel': 'Read on quran.com',
    },
    {
      'number': 2,
      'id': 'hadith:bukhari:4343',
      'kind': 'hadith',
      'citation': 'Sahih al-Bukhari 4343',
      'grade': 'Sahih',
      'text':
          'Narrated X: The Prophet (ﷺ) said, "All intoxicants are prohibited."',
      'foundIn': 'UmmahAPI Hadith',
      'url': 'https://sunnah.com/bukhari:4343',
      'urlLabel': 'Read on sunnah.com',
    },
  ],
};

class FakeClient implements AskNurClient {
  FakeClient(this.reply, {this.configured = true});
  Future<AskNurResult> Function(String question) reply;
  final bool configured;
  final List<String> questions = [];

  @override
  bool get isConfigured => configured;

  @override
  Future<AskNurResult> ask(String question, {CancelToken? cancelToken}) {
    questions.add(question);
    return reply(question);
  }
}

/// Answers every request with a fixed status and JSON body, and records it.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.status, this.body);
  final int status;
  final Object body;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<void> pumpScreen(WidgetTester tester, AskNurClient client) async {
  await tester.pumpWidget(MaterialApp(home: AskNurScreen(client: client)));
  await tester.pump();
}

Future<void> ask(WidgetTester tester, String question) async {
  await tester.enterText(find.byType(TextField), question);
  await tester.tap(find.byTooltip('Send'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('reading the server answer', () {
    test('an ok answer keeps the paragraph and its numbered sources', () {
      final r = AskNurResult.fromJson(okJson());
      expect(r.status, AskNurStatus.ok);
      expect(r.answer, answerText);
      expect(r.sources.map((s) => s.number), [1, 2]);
      final verse = r.sources.first;
      expect(verse.kind, AskNurSourceKind.quran);
      expect(verse.citation, 'Quran 2:195 (Al-Baqarah)');
      expect(verse.grade, isNull);
      expect(verse.foundIn, 'UmmahAPI Quran');
      expect(verse.url, 'https://quran.com/2/195');
      final hadith = r.sources.last;
      expect(hadith.kind, AskNurSourceKind.hadith);
      expect(hadith.grade, 'Sahih');
      expect(hadith.foundIn, 'UmmahAPI Hadith');
    });

    test('safety, off-topic and nothing-found answers are recognised', () {
      final crisis = AskNurResult.fromJson({
        'status': 'crisis',
        'answer': 'call 999',
      });
      expect(crisis.status, AskNurStatus.crisis);
      expect(crisis.answer, 'call 999');
      expect(
        AskNurResult.fromJson({'status': 'not_islamic'}).status,
        AskNurStatus.notIslamic,
      );
      expect(AskNurResult.fromJson({'status': 'no_results'}).sources, isEmpty);
    });

    test('an unknown answer becomes a readable error', () {
      expect(
        () => AskNurResult.fromJson({
          'status': 'error',
          'message': 'Database down.',
        }),
        throwsA(
          isA<AskNurException>().having(
            (e) => e.message,
            'message',
            'Database down.',
          ),
        ),
      );
    });
  });

  group('AskNurApi', () {
    test('posts the question to /ask and reads the answer', () async {
      final adapter = FakeAdapter(200, okJson());
      final api = AskNurApi(
        baseUrl: 'https://example.test/',
        dio: Dio()..httpClientAdapter = adapter,
      );
      final r = await api.ask('Is smoking haram?');
      expect(adapter.last!.uri.toString(), 'https://example.test/ask');
      expect(adapter.last!.data, {'question': 'Is smoking haram?'});
      expect(r.sources.last.citation, 'Sahih al-Bukhari 4343');
    });

    test("shows the server's message when it refuses", () async {
      final adapter = FakeAdapter(503, {
        'status': 'error',
        'message': "Ask Nur's AI is not set up on the server yet.",
      });
      final api = AskNurApi(
        baseUrl: 'https://example.test',
        dio: Dio()..httpClientAdapter = adapter,
      );
      expect(
        api.ask('x'),
        throwsA(
          isA<AskNurException>().having(
            (e) => e.message,
            'm',
            "Ask Nur's AI is not set up on the server yet.",
          ),
        ),
      );
    });

    test('without a server address it says it is not set up', () {
      final api = AskNurApi(baseUrl: '');
      expect(api.isConfigured, isFalse);
      expect(api.ask('x'), throwsA(isA<AskNurException>()));
    });
  });

  group('Ask Nur screen', () {
    testWidgets(
      'shows one paragraph, then the references and where they were found',
      (tester) async {
        final client = FakeClient((_) async => AskNurResult.fromJson(okJson()));
        await pumpScreen(tester, client);
        await ask(tester, 'Is smoking haram?');

        expect(client.questions, ['Is smoking haram?']);
        expect(find.text(answerText), findsOneWidget);
        expect(find.text('References'), findsOneWidget);
        expect(find.text('[1]'), findsOneWidget);
        expect(find.text('Quran 2:195 (Al-Baqarah)'), findsOneWidget);
        expect(find.text('Found in UmmahAPI Quran'), findsOneWidget);
        expect(find.text('Sahih al-Bukhari 4343'), findsOneWidget);
        expect(find.text('Sahih · Found in UmmahAPI Hadith'), findsOneWidget);

        // Nothing else: no reference cards, no other-references button.
        expect(find.text('Top reference'), findsNothing);
        expect(find.textContaining('other references'), findsNothing);
        expect(find.text('Read on quran.com'), findsNothing);

        // Tapping a reference shows its text and link.
        await tester.tap(find.text('Quran 2:195 (Al-Baqarah)'));
        await tester.pumpAndSettle();
        expect(find.textContaining('into destruction'), findsOneWidget);
        expect(find.text('Read on quran.com'), findsOneWidget);
      },
    );

    testWidgets('when nothing is found it says so in one line', (tester) async {
      await pumpScreen(
        tester,
        FakeClient(
          (_) async => AskNurResult.fromJson({
            'status': 'no_results',
            'answer': 'The Quran verses and hadith found do not address this.',
          }),
        ),
      );
      await ask(tester, 'asdf qwer');
      expect(
        find.text('The Quran verses and hadith found do not address this.'),
        findsOneWidget,
      );
      expect(find.text('References'), findsNothing);
    });

    testWidgets('someone in danger gets the safety message, not an answer', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        FakeClient(
          (_) async => AskNurResult.fromJson({
            'status': 'crisis',
            'answer': 'Please call 999.',
          }),
        ),
      );
      await ask(tester, 'I want to end my life');
      expect(find.text('Please call 999.'), findsOneWidget);
      expect(find.text('References'), findsNothing);
    });

    testWidgets('a connection problem shows the message and can be retried', (
      tester,
    ) async {
      var calls = 0;
      final client = FakeClient((_) async {
        calls++;
        if (calls == 1) throw const AskNurException("Couldn't reach Ask Nur.");
        return AskNurResult.fromJson(okJson());
      });
      await pumpScreen(tester, client);
      await ask(tester, 'Is smoking haram?');
      expect(find.text("Couldn't reach Ask Nur."), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.text('References'), findsOneWidget);

      // Scroll back to the top: the question is on screen once, not twice.
      await tester.drag(find.byType(ListView), const Offset(0, 3000));
      await tester.pumpAndSettle();
      expect(find.text('Is smoking haram?'), findsOneWidget);
      expect(find.text("Couldn't reach Ask Nur."), findsNothing);
    });

    testWidgets('an empty question is not sent', (tester) async {
      final client = FakeClient((_) async => AskNurResult.fromJson(okJson()));
      await pumpScreen(tester, client);
      await tester.tap(find.byTooltip('Send'));
      await tester.pump();
      expect(find.text('Type a question first.'), findsOneWidget);
      expect(client.questions, isEmpty);
    });

    testWidgets('without a server it explains that it is not connected', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        FakeClient(
          (_) async => AskNurResult.fromJson(okJson()),
          configured: false,
        ),
      );
      expect(
        find.textContaining('not connected to its server'),
        findsOneWidget,
      );
    });
  });
}
