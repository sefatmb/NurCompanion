import 'notification_sound.dart';

/// One notification that should fire at a specific moment.
/// Every notification type (prayer, jamaat, Sehri/Iftar, future ones)
/// produces a list of these, and the service schedules them.
class ScheduledAlert {
  const ScheduledAlert({
    required this.key,
    required this.title,
    required this.body,
    required this.time,
    required this.sound,
  });

  /// A stable unique name, e.g. 'waqt_fajr_2026-10-21'.
  final String key;
  final String title;
  final String body;
  final DateTime time;
  final NotificationSound sound;

  /// Notification id derived from the key. The same key always gives the
  /// same id, so rescheduling an alert replaces it instead of duplicating it.
  int get id {
    var hash = 0x811C9DC5;
    for (final unit in key.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7FFFFFFF;
    }
    return hash;
  }
}