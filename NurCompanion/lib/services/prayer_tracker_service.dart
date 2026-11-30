import 'package:shared_preferences/shared_preferences.dart';

class PrayerTrackerService {
  static const List<String> prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];

  static const String _dayKey = 'prayer_tracker_day';
  static String _doneKey(String prayer) => 'prayer_tracker_$prayer';

  static String _dateString(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  /// The tracking day runs from Fajr to the next Fajr.
  /// Before today's Fajr, we are still in yesterday's tracking day,
  /// so an Isha prayed at 12:30 AM counts toward the previous day.
  static String currentTrackingDay(DateTime now, DateTime todayFajr) {
    final effective =
        now.isBefore(todayFajr) ? now.subtract(const Duration(days: 1)) : now;
    return _dateString(effective);
  }

  /// Loads the ticks. If the tracking day has changed since the last
  /// save, all ticks are cleared first (the Fajr reset).
  static Future<Map<String, bool>> load(DateTime now, DateTime todayFajr) async {
    final prefs = await SharedPreferences.getInstance();
    final today = currentTrackingDay(now, todayFajr);

    if (prefs.getString(_dayKey) != today) {
      for (final p in prayers) {
        await prefs.remove(_doneKey(p));
      }
      await prefs.setString(_dayKey, today);
    }

    return {for (final p in prayers) p: prefs.getBool(_doneKey(p)) ?? false};
  }

  static Future<void> setDone(String prayer, bool done) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_doneKey(prayer), done);
  }
}