import 'package:shared_preferences/shared_preferences.dart';

import '../db/masjid_queries.dart';
import '../models/masjid_model.dart';
import '../services/prayer_settings.dart';
import '../services/prayer_time_service.dart';
import 'alert_type.dart';
import 'alert_type_settings.dart';
import 'alert_types.dart';
import 'notification_service.dart';
import 'scheduled_alert.dart';

/// Last known location, saved whenever the Prayer Times screen loads, so
/// alerts can be built without opening that screen.
class LastLocation {
  const LastLocation(this.lat, this.lng);
  final double lat;
  final double lng;

  static Future<void> save(double lat, double lng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('last_lat', lat);
    await prefs.setDouble('last_lng', lng);
  }

  static Future<LastLocation?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble('last_lat');
    final lng = prefs.getDouble('last_lng');
    if (lat == null || lng == null) return null;
    return LastLocation(lat, lng);
  }
}

/// The masjid the jamaat alerts use. It is chosen on the alarm screen and is
/// separate from whichever masjid is open on the Masjid & Jamaat screen.
class SelectedMasjid {
  static const String _key = 'selected_masjid_id';

  static Future<void> save(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, id);
  }

  static Future<Masjid?> resolve() async {
    final all = await MasjidQueries.getAllMasjids();
    if (all.isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_key);
    for (final m in all) {
      if (m.id == id) return m;
    }
    // Nothing chosen yet, or the chosen masjid was removed: pick the first
    // one and keep it, so browsing masjids elsewhere never changes it.
    final first = all.first;
    if (first.id != null) await prefs.setInt(_key, first.id!);
    return first;
  }
}

class AlertScheduler {
  static const int daysAhead = 7;

  /// To add a new notification type, add an instance here.
  static final List<AlertType> types = [
    WaqtAlertType(),
    JamaatAlertType(),
    PrayerLinkedAlertType(
      id: AlertTypeIds.sehri,
      itemId: 'sehri',
      sourcePrayer: 'Fajr',
      title: 'Sehri',
      nowBody: 'Sehri time is ending (Fajr begins)',
      offsetName: 'Sehri ends',
    ),
    PrayerLinkedAlertType(
      id: AlertTypeIds.iftar,
      itemId: 'iftar',
      sourcePrayer: 'Maghrib',
      title: 'Iftar',
      nowBody: "It's time for Iftar",
      offsetName: 'Iftar',
    ),
  ];

  static bool _running = false;
  static bool _runAgain = false;

  /// Rebuilds and schedules the next [daysAhead] days of alerts.
  /// Safe to call often; overlapping calls are merged.
  static Future<void> rescheduleAll() async {
    if (_running) {
      _runAgain = true;
      return;
    }
    _running = true;
    try {
      do {
        _runAgain = false;
        await _run();
      } while (_runAgain);
    } finally {
      _running = false;
    }
  }

  static Future<void> _run() async {
    final loc = await LastLocation.load();
    if (loc == null) return; // no location known yet

    final prayerSettings = await PrayerSettings.load();
    final service = PrayerTimeService();
    final ctx = AlertContext(
      prayerTimes: (day) =>
          service.getTimesForDate(loc.lat, loc.lng, prayerSettings, day),
      masjid: await SelectedMasjid.resolve(),
    );

    final now = DateTime.now();
    final alerts = <ScheduledAlert>[];
    for (final type in types) {
      final s = await AlertSettingsStore.load(type.id);
      if (!s.anyOn) continue;
      for (var d = 0; d < daysAhead; d++) {
        final day = DateTime(now.year, now.month, now.day + d);
        alerts.addAll(type.build(day, s, ctx));
      }
    }

    await NotificationService.instance.replaceAll(alerts);
  }
}