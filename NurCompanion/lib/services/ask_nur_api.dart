import 'package:dio/dio.dart';

/// Address of the Ask Nur server (the Cloudflare Worker in ask_nur_worker/).
///
/// The online server is used by default. To use another one, set it at build time:
/// `flutter run --dart-define=ASK_NUR_SERVER=http://10.0.2.2:8787`
/// (that one is a local test server, as seen from the Android emulator).
const String askNurServerUrl = String.fromEnvironment(
  'ASK_NUR_SERVER',
  defaultValue: 'https://ask-nur.ask-nur-worker.workers.dev',
);

const int askNurMaxQuestionLength = 500;

enum AskNurSourceKind { quran, hadith }

/// A Quran verse or hadith that the answer cites as [number].
class AskNurSource {
  const AskNurSource({
    required this.number,
    required this.kind,
    required this.citation,
    required this.grade,
    required this.text,
    required this.foundIn,
    required this.url,
    required this.urlLabel,
  });

  /// The [n] used for it in the answer.
  final int number;
  final AskNurSourceKind kind;

  /// For example "Quran 2:195 (Al-Baqarah)" or "Sahih al-Bukhari 5575".
  final String citation;

  /// The hadith grade given by the database (for example "Sahih"), or null.
  final String? grade;

  /// The English translation.
  final String text;

  /// The online database it was found in, for example "UmmahAPI Hadith".
  final String foundIn;

  /// Where to read it: quran.com or sunnah.com.
  final String url;
  final String urlLabel;

  factory AskNurSource.fromJson(Map<String, dynamic> j) => AskNurSource(
    number: j['number'] is int ? j['number'] as int : 0,
    kind: j['kind'] == 'quran'
        ? AskNurSourceKind.quran
        : AskNurSourceKind.hadith,
    citation: _str(j['citation']),
    grade: _optStr(j['grade']),
    text: _str(j['text']),
    foundIn: _optStr(j['foundIn']) ?? 'UmmahAPI',
    url: _str(j['url']),
    urlLabel: _optStr(j['urlLabel']) ?? 'Read online',
  );
}

enum AskNurStatus {
  /// An answer with its sources.
  ok,

  /// Nothing related was found.
  noResults,

  /// Not a question about Islam.
  notIslamic,

  /// The person may be in danger: show the safety message.
  crisis,
}

class AskNurResult {
  const AskNurResult({
    required this.status,
    required this.answer,
    required this.sources,
  });

  final AskNurStatus status;

  /// One paragraph. With [AskNurStatus.ok] it cites [sources] as [1], [2], ...
  final String answer;
  final List<AskNurSource> sources;

  factory AskNurResult.fromJson(Map<String, dynamic> j) {
    final status = switch (j['status']) {
      'ok' => AskNurStatus.ok,
      'no_results' => AskNurStatus.noResults,
      'not_islamic' => AskNurStatus.notIslamic,
      'crisis' => AskNurStatus.crisis,
      _ => throw AskNurException(
        _optStr(j['message']) ??
            'Ask Nur sent an answer the app does not understand.',
      ),
    };
    final sources = j['sources'];
    return AskNurResult(
      status: status,
      answer: _optStr(j['answer']) ?? '',
      sources: sources is List
          ? [
              for (final s in sources)
                if (s is Map<String, dynamic>) AskNurSource.fromJson(s),
            ]
          : const [],
    );
  }
}

/// A problem the user should see (no connection, server error, bad input).
class AskNurException implements Exception {
  const AskNurException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// What the Ask Nur screen needs; tests supply a fake.
abstract interface class AskNurClient {
  bool get isConfigured;
  Future<AskNurResult> ask(String question, {CancelToken? cancelToken});
}

class AskNurApi implements AskNurClient {
  AskNurApi({String baseUrl = askNurServerUrl, Dio? dio})
    : _baseUrl = baseUrl.endsWith('/')
          ? baseUrl.substring(0, baseUrl.length - 1)
          : baseUrl,
      _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              // Gemini is asked twice per question and is sometimes busy;
              // the server gives up after 55 seconds.
              receiveTimeout: const Duration(seconds: 75),
              responseType: ResponseType.json,
            ),
          );

  final String _baseUrl;
  final Dio _dio;

  @override
  bool get isConfigured => _baseUrl.isNotEmpty;

  @override
  Future<AskNurResult> ask(String question, {CancelToken? cancelToken}) async {
    if (!isConfigured) {
      throw const AskNurException(
        'Ask Nur is not set up: the server address is missing.',
      );
    }
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '$_baseUrl/ask',
        data: {'question': question},
        cancelToken: cancelToken,
      );
      final body = res.data;
      if (body == null) {
        throw const AskNurException(
          'Ask Nur sent an empty answer. Please try again.',
        );
      }
      return AskNurResult.fromJson(body);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) rethrow;
      final data = e.response?.data;
      final serverMessage = data is Map<String, dynamic>
          ? _optStr(data['message'])
          : null;
      if (serverMessage != null) throw AskNurException(serverMessage);
      throw const AskNurException(
        "Couldn't reach Ask Nur. Check your internet connection and try again.",
      );
    }
  }
}

String _str(Object? v) => v is String ? v : (v == null ? '' : '$v');
String? _optStr(Object? v) =>
    v is String && v.trim().isNotEmpty ? v.trim() : null;
