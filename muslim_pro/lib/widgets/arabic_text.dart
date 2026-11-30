import 'package:flutter/material.dart';
import '../services/arabic_font_settings.dart';

/// Use this for any Arabic reading text. It applies the font the user chose
/// and rebuilds by itself when they change it. English text stays untouched.
class ArabicText extends StatelessWidget {
  final String text;
  final double fontSize;
  final double height;
  final FontWeight? fontWeight;
  final Color? color;
  final TextAlign textAlign;

  const ArabicText(
    this.text, {
    super.key,
    this.fontSize = 26,
    this.height = 1.5,
    this.fontWeight,
    this.color,
    this.textAlign = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    ArabicFontSettings.instance.ensureLoaded(); // reads the saved choice once
    return ValueListenableBuilder<String>(
      valueListenable: ArabicFontSettings.instance.fontKey,
      builder: (_, _, _) {
        final f = ArabicFontSettings.instance.current;
        return Text(
          text,
          textAlign: textAlign,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: f.family,
            fontSize: fontSize * f.scale,
            height: f.height ?? height,
            // Only the regular weight is bundled, so the added fonts ignore
            // bold/semi-bold instead of faking it (fake bold smudges diacritics).
            fontWeight: f.family == null ? fontWeight : FontWeight.w400,
            color: color,
          ),
        );
      },
    );
  }
}