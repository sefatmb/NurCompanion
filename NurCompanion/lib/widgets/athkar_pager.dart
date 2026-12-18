import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/athkar_model.dart';
import 'arabic_font_picker.dart';
import 'arabic_text.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF336B79);
const Color _cream = Color(0xFFF7F4EB);
const Color _green = Color(0xFF3E8E5B);
const Color _textDark = Color(0xFF1F1F1F);

// ===================================================================
// ICONS
// To change an svg, edit the path on that line. Without an svg path,
// the Material icon is used.
// ===================================================================
class _AppIcon {
  const _AppIcon(this.fallback, {this.svg});

  final IconData fallback;
  final String? svg;
}

const _AppIcon _backIcon =
    _AppIcon(Icons.arrow_back, svg: 'assets/icons/back.svg');
const _AppIcon _fontIcon =
    _AppIcon(Icons.text_fields, svg: 'assets/icons/font.svg');
const _AppIcon _resetIcon =
    _AppIcon(Icons.refresh, svg: 'assets/icons/refresh.svg');
const _AppIcon _checkIcon =
    _AppIcon(Icons.check, svg: 'assets/icons/check.svg');
const _AppIcon _prevIcon =
    _AppIcon(Icons.arrow_back, svg: 'assets/icons/back.svg');
const _AppIcon _nextIcon =
    _AppIcon(Icons.arrow_forward, svg: 'assets/icons/front.svg');

/// Draws the svg if the icon has one, otherwise the Material fallback.
Widget _iconWidget(_AppIcon icon, {required double size, required Color color}) {
  final svg = icon.svg;
  if (svg == null) {
    return Icon(icon.fallback, size: size, color: color);
  }
  return SvgPicture.asset(
    svg,
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}

/// The page design shared by the morning, evening and sleep zikr screens.
class AthkarPager extends StatelessWidget {
  const AthkarPager({
    super.key,
    required this.title,
    required this.athkarList,
    required this.controller,
    required this.onIncrement,
    required this.onReset,
  });

  final String title;
  final List<Athkar> athkarList;
  final PageController controller;
  final void Function(int index) onIncrement;
  final VoidCallback onReset;

  /// Arabic text. If it has a second line (e.g. Bismillah + ayahs), the first
  /// line is shown separately, like before.
  Widget _arabicBlock(String text) {
    if (text.contains('\n')) {
      final parts = text.split('\n');
      return Column(
        children: [
          ArabicText(
            parts[0], // The Bismillah
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: _textDark,
          ),
          const SizedBox(height: 12),
          ArabicText(
            parts[1], // The Ayahs
            fontSize: 26,
            height: 1.6,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ],
      );
    }
    return ArabicText(
      text,
      fontSize: 26,
      fontWeight: FontWeight.w600,
      color: _textDark,
    );
  }

  /// White box with a soft teal outline: "Why recite it", the benefit and its source.
  Widget _benefitBox(Athkar athkar) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _teal.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Why recite it',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: _teal,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            athkar.benefit,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _textDark,
              height: 1.45,
              fontFamily: 'Inter',
            ),
          ),
          if (athkar.source.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              athkar.source,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF7A7A7A),
                fontFamily: 'Inter',
              ),
            ),
          ],
          if (athkar.link.isNotEmpty) ...[
            const SizedBox(height: 6),
            Builder(
              builder: (context) => InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _openLink(context, athkar.link),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.open_in_new, size: 16, color: _teal),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Read on ${athkar.link.replaceFirst('https://', '')}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _teal,
                            decoration: TextDecoration.underline,
                            decorationColor: _teal,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Opens the hadith page in the browser; shows a short message if it can't.
  Future<void> _openLink(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't open the link")),
      );
    }
  }

  /// Floating round arrow button.
  Widget _arrowButton(_AppIcon icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: _iconWidget(icon, size: 24, color: _teal),
        ),
      ),
    );
  }

  /// Asks before resetting, so a stray tap can't wipe the counters.
  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Reset counters?',
          style: TextStyle(
            color: _teal,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
          ),
        ),
        content: Text(
          'All counters in $title will go back to 0.',
          style: const TextStyle(
            color: Color(0xFF3A3A3A),
            fontWeight: FontWeight.w600,
            height: 1.4,
            fontFamily: 'Inter',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'No',
              style: TextStyle(
                color: _teal,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: _teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (confirmed == true) onReset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
        backgroundColor: _teal,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
        leading: IconButton(
          icon: _iconWidget(_backIcon, size: 24, color: Colors.white),
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          IconButton(
            icon: _iconWidget(_fontIcon, size: 24, color: Colors.white),
            tooltip: 'Arabic font',
            onPressed: () => showArabicFontPicker(context),
          ),
          IconButton(
            icon: _iconWidget(_resetIcon, size: 24, color: Colors.white),
            tooltip: 'Reset All Counters',
            onPressed: () => _confirmReset(context),
          ),
        ],
      ),
      body: PageView.builder(
        controller: controller,
        itemCount: athkarList.length,
        itemBuilder: (context, index) {
          final athkar = athkarList[index];
          final isCompleted = athkar.currentCount >= athkar.targetCount;
          final isFirst = index == 0;
          final isLast = index == athkarList.length - 1;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SingleChildScrollView(
                    // extra bottom space so the floating arrows never cover content
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 110),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Card with the overlapping number badge
                        Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 28),
                              child: Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.fromLTRB(20, 50, 20, 40),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.08),
                                      blurRadius: 15,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: _arabicBlock(athkar.textArabic),
                              ),
                            ),
                            Container(
                              width: 56,
                              height: 56,
                              decoration: const BoxDecoration(
                                color: _teal,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                athkar.id,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Inter',
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),

                        // Transliteration
                        Text(
                          athkar.transliteration,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: _teal,
                            height: 1.4,
                            fontFamily: 'Inter',
                          ),
                        ),

                        const SizedBox(height: 24),

                        // English translation
                        Text(
                          "\"${athkar.translation}\"",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF3A3A3A),
                            height: 1.4,
                            fontFamily: 'Inter',
                          ),
                        ),

                        // What it does, and where that comes from
                        if (athkar.benefit.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          _benefitBox(athkar),
                        ],

                        const SizedBox(height: 40),

                        // Circular counter button
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: isCompleted ? null : () => onIncrement(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              color: isCompleted ? _green : _teal,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: isCompleted
                                ? _iconWidget(_checkIcon,
                                    size: 40, color: Colors.white)
                                : Text(
                                    '${athkar.currentCount} / ${athkar.targetCount}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Floating arrows: none on the sides that have no page
                  if (!isFirst)
                    Positioned(
                      left: 20,
                      bottom: 20,
                      child: _arrowButton(
                        _prevIcon,
                        () => controller.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        ),
                      ),
                    ),
                  if (!isLast)
                    Positioned(
                      right: 20,
                      bottom: 20,
                      child: _arrowButton(
                        _nextIcon,
                        () => controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}