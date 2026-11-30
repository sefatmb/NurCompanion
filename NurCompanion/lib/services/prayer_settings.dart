import 'package:shared_preferences/shared_preferences.dart';

class PrayerSettings {
  final String method; // key from `methods` below
  final bool hanafi; // true = Hanafi Asr, false = Shafi/standard Asr

  const PrayerSettings({this.method = 'karachi', this.hanafi = true});

  /// key -> display name
  static const methods = <String, String>{
    'karachi': 'Univ. of Islamic Sciences, Karachi',
    'muslimWorldLeague': 'Muslim World League',
    'egyptian': 'Egyptian General Authority',
    'ummAlQura': 'Umm al-Qura (Makkah)',
    'northAmerica': 'ISNA (North America)',
    'moonsightingCommittee': 'Moonsighting Committee',
    'dubai': 'Dubai',
    'kuwait': 'Kuwait',
    'qatar': 'Qatar',
    'singapore': 'Singapore',
    'turkiye': 'Turkey (Diyanet)',
  };

  String get methodName => methods[method] ?? method;

  PrayerSettings copyWith({String? method, bool? hanafi}) =>
      PrayerSettings(method: method ?? this.method, hanafi: hanafi ?? this.hanafi);

  static Future<PrayerSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return PrayerSettings(
      method: prefs.getString('prayer_method') ?? 'karachi',
      hanafi: prefs.getBool('prayer_hanafi') ?? true,
    );
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('prayer_method', method);
    await prefs.setBool('prayer_hanafi', hanafi);
  }
}