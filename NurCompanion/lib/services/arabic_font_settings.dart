import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ArabicFont {
  final String key; // what gets saved on the device
  final String name; // what the user sees
  final String? family; // must match pubspec.yaml; null = the app's normal font
  final double scale; // multiplies every fontSize (tune after testing)
  final double? height; // line height; null = use the height the screen asked for

  const ArabicFont({
    required this.key,
    required this.name,
    this.family,
    this.scale = 1.0,
    this.height,
  });
}

class ArabicFontSettings {
  ArabicFontSettings._();
  static final ArabicFontSettings instance = ArabicFontSettings._();

  static const fonts = <ArabicFont>[
    ArabicFont(key: 'default', name: 'Noto Naskh (Default)'),
    //ArabicFont(key: 'nastaleeq', name: 'Nastaleeq', family: 'Nastaleeq', height: 1.8),
    ArabicFont(key: 'amiri', name: 'Amiri', family: 'Amiri', height: 2.5),
    ArabicFont(key: 'scheherazade', name: 'Scheherazade New',family: 'ScheherazadeNew',height: 2.5),
  ];

  static const _prefKey = 'arabic_font';

  /// Screens listen to this, so a change shows up immediately.
  final ValueNotifier<String> fontKey = ValueNotifier('default');
  bool _loadStarted = false;

  ArabicFont get current => fonts.firstWhere(
        (f) => f.key == fontKey.value,
        orElse: () => fonts.first,
      );

  /// Safe to call many times; only the first call reads the saved choice.
  Future<void> ensureLoaded() async {
    if (_loadStarted) return;
    _loadStarted = true;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved != null && fonts.any((f) => f.key == saved)) {
      fontKey.value = saved;
    }
  }

  Future<void> select(String key) async {
    _loadStarted = true; // a choice made now wins over a late load
    fontKey.value = key;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, key);
  }
}