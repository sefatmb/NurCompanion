import 'package:flutter/services.dart';
import 'scheduled_alert.dart';

/// Talks to the Kotlin side that plays alarm and azan alerts.
class NativeAlarms {
  static const MethodChannel _channel = MethodChannel('nur_companion/native_alarms');

  static Future<void> scheduleOne(ScheduledAlert a) async {
    await _channel.invokeMethod('scheduleOne', {
      'id': a.id,
      'timeMillis': a.time.millisecondsSinceEpoch,
      'title': a.title,
      'body': a.body,
      'kind': a.sound.name,
    });
  }

  /// Starts an alarm/azan right now (used by the preview buttons).
  static Future<void> playNow(ScheduledAlert a) async {
    await _channel.invokeMethod('playNow', {
      'id': a.id,
      'timeMillis': a.time.millisecondsSinceEpoch,
      'title': a.title,
      'body': a.body,
      'kind': a.sound.name,
    });
  }

  /// Cancels all pending alarm/azan alerts (pending snoozes are kept).
  static Future<void> cancelAll() async {
    await _channel.invokeMethod('cancelAll');
  }
}