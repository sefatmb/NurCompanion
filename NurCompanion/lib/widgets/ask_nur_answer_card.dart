import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

import 'package:url_launcher/url_launcher.dart';

import '../services/ask_nur_api.dart';

const Color _teal = Color(0xFF16968A);
const Color _textDark = Color(0xFF1E2A29);
const Color _textSoft = Color(0xFF3D4A49);
const Color _textMuted = Color(0xFF6E7C7A);

/// Ask Nur's answer: one paragraph that cites its sources as [1], [2], ...,
/// then the list of those sources with where each was found.
class AskNurAnswerCard extends StatelessWidget {
  const AskNurAnswerCard({super.key, required this.result});

  final AskNurResult result;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _paragraph(result.answer),
          if (result.sources.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'References',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: _teal,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 6),
            for (final s in result.sources) _SourceTile(source: s),
          ],
        ],
      ),
    );
  }

  /// The answer, with each [n] drawn in the app's colour.
  static Widget _paragraph(String answer) {
    const base = TextStyle(
      fontSize: 15.5,
      color: _textDark,
      height: 1.55,
      fontFamily: 'Inter',
    );
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in RegExp(r'\[\d+\]').allMatches(answer)) {
      if (m.start > last) {
        spans.add(TextSpan(text: answer.substring(last, m.start)));
      }
      spans.add(
        TextSpan(
          text: m.group(0),
          style: const TextStyle(
            color: _teal,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      );
      last = m.end;
    }
    if (last < answer.length) spans.add(TextSpan(text: answer.substring(last)));
    return Text.rich(TextSpan(style: base, children: spans));
  }
}

/// One source: its number and citation, grade, the database it was found in
/// and a link to read it. Tapping it shows the text.
class _SourceTile extends StatefulWidget {
  const _SourceTile({required this.source});

  final AskNurSource source;

  @override
  State<_SourceTile> createState() => _SourceTileState();
}

class _SourceTileState extends State<_SourceTile> {
  bool _open = false;

  AskNurSource get s => widget.source;

  Future<void> _launch() async {
    final ok = await launchUrl(
      Uri.parse(s.url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Couldn't open the link.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final details = [
      if (s.grade != null) s.grade!,
      'Found in ${s.foundIn}',
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 1),
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 30,
                    child: Text(
                      '[${s.number}]',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _teal,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.citation,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: _textDark,
                            fontFamily: 'Inter',
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          details,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: _textMuted,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _open ? Icons.expand_less : Icons.expand_more,
                    color: _textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_open) ...[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(left: 30, bottom: 4),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              s.text,
              style: const TextStyle(
                fontSize: 14,
                color: _textSoft,
                height: 1.5,
                fontFamily: 'Inter',
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 22),
            child: TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
              onPressed: _launch,
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text(s.urlLabel),
            ),
          ),
        ],
      ],
    );
  }
}
