import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

import 'package:flutter_svg/flutter_svg.dart';

import '../services/ask_nur_api.dart';
import '../widgets/ask_nur_answer_card.dart';

const Color _teal = Color(0xFF16968A);
const Color _cream = Color(0xFFF4F8F7);
const Color _brown = Color(0xFF16968A);
const Color _textDark = Color(0xFF1E2A29);
const Color _textSoft = Color(0xFF3D4A49);

/// Shown on the screen at all times.
const String askNurDisclaimer =
    'Answers come from the Quran and hadith found online, not a fatwa. Ask a qualified scholar for personal rulings.';

/// Example questions on the empty screen. Tapping one sends exactly this text.
const List<String> askNurExamples = [
  'Is smoking haram?',
  'What if I miss Fajr because I overslept?',
  'How should I treat my parents?',
  'রোজা রাখার ফজিলত কী?',
];

// ---------- chat items (kept in memory only; cleared on leave) ----------

sealed class _ChatItem {}

class _Question extends _ChatItem {
  _Question(this.text);
  final String text;
}

class _Result extends _ChatItem {
  _Result(this.result);
  final AskNurResult result;
}

class _Failure extends _ChatItem {
  _Failure(this.question, this.message);
  final String question;
  final String message;
}

/// Ask Nur: the server searches the Quran and hadith online for the question
/// and Gemini answers in one paragraph from what was found. The screen shows
/// that paragraph and the sources it cites, with where each was found.
class AskNurScreen extends StatefulWidget {
  const AskNurScreen({super.key, this.client});

  /// Lets tests supply a fake server; the app uses [AskNurApi].
  final AskNurClient? client;

  @override
  State<AskNurScreen> createState() => _AskNurScreenState();
}

class _AskNurScreenState extends State<AskNurScreen> {
  late final AskNurClient _client = widget.client ?? AskNurApi();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_ChatItem> _items = [];
  String? _inputError;
  CancelToken? _pending;

  bool get _searching => _pending != null;

  @override
  void dispose() {
    _pending?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ---------- sending ----------

  Future<void> _send([String? text]) async {
    if (_searching) return;
    final question = (text ?? _input.text).trim();
    if (question.isEmpty) {
      setState(() => _inputError = 'Type a question first.');
      return;
    }
    if (question.length > askNurMaxQuestionLength) {
      setState(
        () => _inputError =
            'Please keep your question under $askNurMaxQuestionLength characters.',
      );
      return;
    }

    final token = CancelToken();
    setState(() {
      _inputError = null;
      _items.removeWhere(
        (i) => i is _Failure,
      ); // a new question replaces an old error
      _items.add(_Question(question));
      _pending = token;
      _input.clear();
    });
    _scrollToEnd();

    _ChatItem item;
    try {
      item = _Result(await _client.ask(question, cancelToken: token));
    } on AskNurException catch (e) {
      item = _Failure(question, e.message);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) return;
      item = _Failure(
        question,
        "Couldn't reach Ask Nur. Check your internet connection and try again.",
      );
    } catch (_) {
      item = _Failure(question, 'Something went wrong. Please try again.');
    }
    if (!mounted || token.isCancelled) return;
    setState(() {
      _pending = null;
      _items.add(item);
    });
    _scrollToEnd();
  }

  void _cancel() {
    final token = _pending;
    if (token == null) return;
    token.cancel();
    setState(() {
      _pending = null;
      if (_items.isNotEmpty && _items.last is _Question) {
        _input.text =
            (_items.removeLast() as _Question).text; // keep what they typed
      }
    });
  }

  void _retry(_Failure f) {
    setState(() {
      _items.remove(f);
      if (_items.isNotEmpty && _items.last is _Question) _items.removeLast();
    });
    _send(f.question);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  // ---------- menu ----------

  Future<void> _newChat() async {
    if (_items.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Start a new chat?'),
        content: const Text(
          'This clears the questions and references on this screen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      _pending?.cancel();
      setState(() {
        _pending = null;
        _items.clear();
        _input.clear();
        _inputError = null;
      });
    }
  }

  void _showInfo(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showHowItWorks() => _showInfo(
    'How Ask Nur works',
    '1. Google Gemini (an AI) turns your question into search words: the topic '
        'itself and the wider principles Islam relates it to. For example, smoking '
        'leads to harm, intoxicants and wasting wealth.\n\n'
        '2. Online databases (UmmahAPI Quran and UmmahAPI Hadith, with Bukhari, Muslim, '
        'the Sunan, Muwatta Malik and others) are searched with those words.\n\n'
        '3. Gemini writes one paragraph using only the verses and hadith that were '
        'found, and marks each point with its source, like [1].\n\n'
        '4. Under the answer, each source shows its reference (surah and verse, or '
        'collection and number), its grade, the database it was found in, and a '
        'quran.com or sunnah.com link so you can check it yourself.\n\n'
        'The AI can make mistakes, so check the sources. Grades come from the database. '
        'For a ruling on your own situation, ask a qualified scholar.',
  );

  void _showPrivacy() => _showInfo(
    'Privacy',
    'Your question is sent to the Ask Nur server, which sends it to Google Gemini '
        'to choose search words and write the answer. Google may use questions sent '
        'to its free Gemini service to improve its products, so please do not include '
        'personal details. Only the search words are sent to the Quran and hadith database.\n\n'
        'The app does not save your questions: the chat is cleared when you leave '
        'this screen or start a new chat.',
  );

  // ---------- UI pieces ----------

  Widget _disclaimerBar() => Container(
    width: double.infinity,
    color: const Color(0xFFE2F3F1),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: const Row(
      children: [
        Icon(Icons.info_outline, size: 16, color: _brown),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            askNurDisclaimer,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0E7268),
              height: 1.3,
              fontFamily: 'Inter',
            ),
          ),
        ),
      ],
    ),
  );

  Widget _emptyState() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
      children: [
        Center(
          child: Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              'assets/icons/quran.svg',
              width: 36,
              height: 36,
              colorFilter: const ColorFilter.mode(_brown, BlendMode.srcIn),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Ask about Islam',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: _textDark,
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Ask in English, Bangla or Arabic. Ask Nur searches the Quran and hadith online '
          'and answers in one paragraph, with the reference for every point.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14.5,
            color: _textSoft,
            height: 1.45,
            fontFamily: 'Inter',
          ),
        ),
        Center(
          child: TextButton(
            onPressed: _showHowItWorks,
            child: const Text('How it works'),
          ),
        ),
        if (!_client.isConfigured)
          _note(
            Icons.cloud_off,
            'Ask Nur is not connected to its server yet, so questions cannot be searched. '
            'The app needs to be built with the server address (see ask_nur_worker/README.md).',
          ),
        const SizedBox(height: 8),
        const Text(
          'Try one of these',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 8),
        for (final q in askNurExamples)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _send(q),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            q,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: _textDark,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                        const Icon(Icons.north_east, size: 18, color: _teal),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _questionBubble(String text) => Align(
    alignment: Alignment.centerRight,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12, left: 48),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        color: _teal,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(4),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w500,
          height: 1.4,
          fontFamily: 'Inter',
        ),
      ),
    ),
  );

  /// A plain message card (no results, off topic, safety, errors).
  Widget _note(
    IconData icon,
    String text, {
    Color color = _textSoft,
    Widget? action,
  }) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: _brown),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 14.5,
                  color: color,
                  height: 1.45,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ],
        ),
        if (action != null)
          Align(alignment: Alignment.centerRight, child: action),
      ],
    ),
  );

  Widget _result(_Result item) {
    final r = item.result;
    switch (r.status) {
      case AskNurStatus.crisis:
        return _note(Icons.favorite_outline, r.answer, color: _textDark);
      case AskNurStatus.notIslamic:
        return _note(
          Icons.block,
          r.answer.isEmpty
              ? 'This does not look like a question about Islam.'
              : r.answer,
        );
      case AskNurStatus.noResults:
        return _note(
          Icons.search_off,
          r.answer.isEmpty
              ? 'Nothing related was found. Try other words.'
              : r.answer,
        );
      case AskNurStatus.ok:
        return AskNurAnswerCard(result: r);
    }
  }

  Widget _searchingRow() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: _teal),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Text(
            'Searching the Quran and hadith…',
            style: TextStyle(
              fontSize: 14,
              color: _textSoft,
              fontFamily: 'Inter',
            ),
          ),
        ),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
          onPressed: _cancel,
          child: const Text('Cancel'),
        ),
      ],
    ),
  );

  Widget _chatList() => ListView(
    controller: _scroll,
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    children: [
      for (final item in _items)
        switch (item) {
          _Question q => _questionBubble(q.text),
          _Result r => _result(r),
          _Failure f => _note(
            Icons.error_outline,
            f.message,
            action: TextButton(
              onPressed: () => _retry(f),
              child: const Text('Retry'),
            ),
          ),
        },
      if (_searching) _searchingRow(),
    ],
  );

  Widget _composer() => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 12,
          offset: const Offset(0, -2),
        ),
      ],
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                minLines: 1,
                maxLines: 4,
                maxLength: askNurMaxQuestionLength,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                onChanged: (_) {
                  if (_inputError != null) setState(() => _inputError = null);
                },
                decoration: InputDecoration(
                  hintText: 'Ask a question about Islam…',
                  counterText: '',
                  errorText: _inputError,
                  filled: true,
                  fillColor: _cream,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: EdgeInsets.only(bottom: _inputError == null ? 0 : 22),
              child: IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: _teal,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48),
                ),
                tooltip: 'Send',
                onPressed: _searching ? null : () => _send(),
                icon: const Icon(Icons.send_rounded),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          tooltip: 'Back',
          icon: SvgPicture.asset(
            'assets/icons/back.svg',
            width: 24,
            height: 24,
            colorFilter: const ColorFilter.mode(
              AppColors.textDark,
              BlendMode.srcIn,
            ),
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Ask Nur',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 19,
            fontWeight: FontWeight.w700,
            fontFamily: 'Inter',
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'More',
            icon: const Icon(Icons.more_vert, color: AppColors.textDark),
            onSelected: (v) {
              switch (v) {
                case 'new':
                  _newChat();
                case 'how':
                  _showHowItWorks();
                default:
                  _showPrivacy();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'new', child: Text('New chat')),
              PopupMenuItem(value: 'how', child: Text('How it works')),
              PopupMenuItem(value: 'privacy', child: Text('Privacy')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _disclaimerBar(),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: _items.isEmpty && !_searching
                    ? _emptyState()
                    : _chatList(),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: _composer(),
            ),
          ),
        ],
      ),
    );
  }
}
