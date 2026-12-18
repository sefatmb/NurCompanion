// lib/models/athkar_model.dart
class Athkar {
  final String id;
  final String textArabic;
  final String transliteration;
  final String translation;
  final String duaName;

  /// What reciting it does, in plain words (shown under the translation).
  final String benefit;

  /// Where the benefit comes from, e.g. 'Sahih al-Bukhari 6306'.
  final String source;

  /// Web page where the hadith can be read (sunnah.com).
  final String link;

  final int targetCount;
  int currentCount;

  Athkar({
    required this.id,
    required this.textArabic,
    required this.transliteration,
    required this.translation,
    this.duaName = '',
    this.benefit = '',
    this.source = '',
    this.link = '',
    this.targetCount = 1,
    this.currentCount = 0,
  });
}
