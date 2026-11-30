import '../models/masjid_model.dart';
import 'alert_type_settings.dart';
import 'scheduled_alert.dart';

/// Everything a notification type may need to build its alerts.
class AlertContext {
  const AlertContext({required this.prayerTimes, this.masjid});

  /// Prayer times for a given day, keyed 'Fajr', 'Dhuhr', 'Asr', ...
  final Map<String, DateTime> Function(DateTime day) prayerTimes;

  /// The selected masjid, or null if none exists.
  final Masjid? masjid;
}

/// A kind of notification. To add a new one, extend this, then add an
/// instance to AlertScheduler.types.
abstract class AlertType {
  String get id;

  /// The individual things the user can switch on for this type.
  List<String> get items;

  List<ScheduledAlert> build(
    DateTime day,
    AlertTypeSettings settings,
    AlertContext ctx,
  );
}

class AlertItems {
  static const List<String> prayers = [
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  ];

  static const Map<String, String> label = {
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr',
    'maghrib': 'Maghrib',
    'isha': 'Isha',
  };
}

String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Wording for a non-zero offset, e.g. "Fajr in 10 min".
String offsetText(String name, int minutesBefore) {
  return minutesBefore > 0
      ? '$name in $minutesBefore min'
      : '$name began ${-minutesBefore} min ago';
}