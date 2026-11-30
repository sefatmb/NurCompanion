import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:android_intent_plus/android_intent.dart';
import 'notification_sound.dart';
import 'scheduled_alert.dart';
import 'native_alarms.dart';

/// What `ensurePermissions` found.
enum AlertPermission { granted, notificationsDenied, exactAlarmsDenied }

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    if (_ready) return;

    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC); // alerts use absolute instants, still correct
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    final android = _android;
    if (android != null) {
      for (final s in NotificationSound.values) {
        await android.createNotificationChannel(
          AndroidNotificationChannel(
            s.channelId,
            s.channelName,
            description: NotificationSound.channelDescription,
            importance: Importance.max,
            playSound: true,
            sound: _soundFor(s),
            audioAttributesUsage: _usageFor(s),
          ),
        );
      }
    }
    _ready = true;
  }
  
  AndroidNotificationSound? _soundFor(NotificationSound s) {
    if (s == NotificationSound.standard) return null;
    if (s == NotificationSound.alarm) {
      return const UriAndroidNotificationSound(
          'content://settings/system/alarm_alert');
    }
    // azan, azan2 ... azan5: the enum name is the file name in res/raw
    return RawResourceAndroidNotificationSound(s.name);
  }

  AudioAttributesUsage _usageFor(NotificationSound s) {
    return s == NotificationSound.alarm
        ? AudioAttributesUsage.alarm
        : AudioAttributesUsage.notification;
  }

  /// Asks for notification permission and exact-alarm permission.
  Future<bool> requestPermissions() async {
    final android = _android;
    if (android == null) return true;
    final notif = await android.requestNotificationsPermission() ?? true;
    final exact = await android.requestExactAlarmsPermission() ?? true;
    return notif && exact;
  }

  /// True if the user has allowed notifications for this app.
  Future<bool> notificationsAllowed() async {
    await init();
    return await _android?.areNotificationsEnabled() ?? true;
  }

  /// Asks for anything that's missing, then re-checks what Android really
  /// granted (the answers from the popups are not trusted).
  /// [needExactAlarms] is false for previews, which only need notifications.
  Future<AlertPermission> ensurePermissions({bool needExactAlarms = true}) async {
    await init();
    final android = _android;
    if (android == null) return AlertPermission.granted;

    if (!(await android.areNotificationsEnabled() ?? true)) {
      await android.requestNotificationsPermission();
    }
    if (!(await android.areNotificationsEnabled() ?? true)) {
      return AlertPermission.notificationsDenied;
    }

    if (needExactAlarms) {
      if (!(await android.canScheduleExactNotifications() ?? true)) {
        await android.requestExactAlarmsPermission();
      }
      if (!(await android.canScheduleExactNotifications() ?? true)) {
        return AlertPermission.exactAlarmsDenied;
      }
    }
    return AlertPermission.granted;
  }

  /// Opens the system page where "Alarms & reminders" can be allowed.
  Future<void> openExactAlarmSettings() async {
    await init();
    await _android?.requestExactAlarmsPermission();
  }

  /// Opens this app's notification settings page directly.
  /// Returns false if the phone couldn't open it.
  Future<bool> openNotificationSettings() async {
    try {
      final intent = AndroidIntent(
        action: 'android.settings.APP_NOTIFICATION_SETTINGS',
        arguments: <String, dynamic>{
          'android.provider.extra.APP_PACKAGE': 'com.group5.nur_companion',
        },
      );
      await intent.launch();
      return true;
    } catch (_) {
      return false;
    }
  }
  
  Future<void> schedule(ScheduledAlert a) async {
    await init();
    if (!a.time.isAfter(DateTime.now())) return;

    // Without notification permission an alarm sound could play with nothing
    // on screen to stop it, so don't schedule anything.
    if (!await notificationsAllowed()) return;

    // Alarm and azan are played by our own Android service (progress bar,
    // buttons, keeps playing until stopped). The default sound stays here.
    if (a.sound != NotificationSound.standard) {
      try {
        await NativeAlarms.scheduleOne(a);
        return;
      } catch (_) {
        // native side unavailable: fall through to a normal notification
      }
    }

    final canExact = await _android?.canScheduleExactNotifications() ?? true;

    await _plugin.zonedSchedule(
      id: a.id,
      title: a.title,
      body: a.body,
      scheduledDate: tz.TZDateTime.from(a.time, tz.local),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          a.sound.channelId,
          a.sound.channelName,
          channelDescription: NotificationSound.channelDescription,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          sound: _soundFor(a.sound),
          audioAttributesUsage: _usageFor(a.sound),
        ),
      ),
      androidScheduleMode: canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
  /// Shows an alert right now (used by the preview buttons).
  Future<void> showNow(ScheduledAlert a) async {
    await init();

    // Alarm and azan: start our playback service directly.
    if (a.sound != NotificationSound.standard) {
      try {
        await NativeAlarms.playNow(a);
        return;
      } catch (_) {
        // native side unavailable: fall through to a normal notification
      }
    }

    await _plugin.show(
      id: a.id,
      title: a.title,
      body: a.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          a.sound.channelId,
          a.sound.channelName,
          channelDescription: NotificationSound.channelDescription,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          sound: _soundFor(a.sound),
          audioAttributesUsage: _usageFor(a.sound),
        ),
      ),
    );
  }

  Future<int> pendingCount() async {
    await init();
    return (await _plugin.pendingNotificationRequests()).length;
  }

  /// Clears everything and schedules the given alerts. We rebuild the whole
  /// upcoming window each time, which keeps things simple and correct.
    Future<void> replaceAll(List<ScheduledAlert> alerts) async {
    await init();
    await _plugin.cancelAll();
    try {
      await NativeAlarms.cancelAll();
    } catch (_) {}
    for (final a in alerts) {
      await schedule(a);
    }
  }

  Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAll();
    try {
      await NativeAlarms.cancelAll();
    } catch (_) {}
  }
}