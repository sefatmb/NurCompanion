import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_sound.dart';

/// Ids of the notification types. A new type = a new id here.
class AlertTypeIds {
  static const String waqt = 'waqt';
  static const String jamaat = 'jamaat';
  static const String sehri = 'sehri';
  static const String iftar = 'iftar';

  /// Default "minutes before" per type (negative would mean after).
  static const Map<String, int> defaultMinutesBefore = {
    waqt: 0,
    jamaat: 10,
    sehri: 30,
    iftar: 0,
  };
}

/// Settings for one item (e.g. Fajr, or Sehri): its own switch, time, sound.
class ItemSettings {
  const ItemSettings({
    this.enabled = false,
    required this.minutesBefore,
    this.sound = NotificationSound.defaultChoice,
  });

  final bool enabled;

  /// Positive = before the time, negative = after.
  final int minutesBefore;
  final NotificationSound sound;

  ItemSettings copyWith({
    bool? enabled,
    int? minutesBefore,
    NotificationSound? sound,
  }) {
    return ItemSettings(
      enabled: enabled ?? this.enabled,
      minutesBefore: minutesBefore ?? this.minutesBefore,
      sound: sound ?? this.sound,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'minutesBefore': minutesBefore,
        'sound': sound.name,
      };

  factory ItemSettings.fromJson(
    Map<String, dynamic> json, {
    required int fallbackMinutes,
  }) {
    return ItemSettings(
      enabled: json['enabled'] == true,
      minutesBefore: json['minutesBefore'] is int
          ? json['minutesBefore'] as int
          : fallbackMinutes,
      sound: NotificationSound.fromName(json['sound'] as String?),
    );
  }
}

/// Settings for one notification type: one [ItemSettings] per item.
class AlertTypeSettings {
  const AlertTypeSettings({
    required this.defaultMinutes,
    this.items = const {},
  });

  /// Time used for items that have no saved settings yet.
  final int defaultMinutes;
  final Map<String, ItemSettings> items;

  ItemSettings of(String item) =>
      items[item] ?? ItemSettings(minutesBefore: defaultMinutes);

  bool isOn(String item) => of(item).enabled;
  int minutesFor(String item) => of(item).minutesBefore;
  NotificationSound soundFor(String item) => of(item).sound;
  bool get anyOn => items.values.any((i) => i.enabled);

  AlertTypeSettings _set(String item, ItemSettings s) => AlertTypeSettings(
        defaultMinutes: defaultMinutes,
        items: {...items, item: s},
      );

  AlertTypeSettings withItem(String item, bool on) =>
      _set(item, of(item).copyWith(enabled: on));

  AlertTypeSettings withOffset(String item, int minutes) =>
      _set(item, of(item).copyWith(minutesBefore: minutes));

  AlertTypeSettings withSound(String item, NotificationSound sound) =>
      _set(item, of(item).copyWith(sound: sound));

  Map<String, dynamic> toJson() => {
        'items': {for (final e in items.entries) e.key: e.value.toJson()},
      };

  factory AlertTypeSettings.fromJson(
    Map<String, dynamic> json, {
    required int fallbackMinutes,
  }) {
    final rawItems = json['items'];
    if (rawItems is Map) {
      return AlertTypeSettings(
        defaultMinutes: fallbackMinutes,
        items: {
          for (final e in rawItems.entries)
            if (e.value is Map)
              e.key.toString(): ItemSettings.fromJson(
                Map<String, dynamic>.from(e.value as Map),
                fallbackMinutes: fallbackMinutes,
              ),
        },
      );
    }

    // Older saved format: one time and sound shared by every item.
    final legacyMinutes = json['minutesBefore'] is int
        ? json['minutesBefore'] as int
        : fallbackMinutes;
    final legacySound = NotificationSound.fromName(json['sound'] as String?);
    final legacyEnabled = json['enabled'];
    return AlertTypeSettings(
      defaultMinutes: legacyMinutes,
      items: legacyEnabled is Map
          ? {
              for (final e in legacyEnabled.entries)
                e.key.toString(): ItemSettings(
                  enabled: e.value == true,
                  minutesBefore: legacyMinutes,
                  sound: legacySound,
                ),
            }
          : const {},
    );
  }
}

/// Saves and loads each type's settings in shared_preferences.
class AlertSettingsStore {
  static String _key(String typeId) => 'notif_type_$typeId';

  static Future<AlertTypeSettings> load(String typeId) async {
    final prefs = await SharedPreferences.getInstance();
    final fallback = AlertTypeIds.defaultMinutesBefore[typeId] ?? 0;
    final raw = prefs.getString(_key(typeId));
    if (raw == null) return AlertTypeSettings(defaultMinutes: fallback);
    try {
      return AlertTypeSettings.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
        fallbackMinutes: fallback,
      );
    } catch (_) {
      return AlertTypeSettings(defaultMinutes: fallback);
    }
  }

  static Future<void> save(String typeId, AlertTypeSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(typeId), jsonEncode(settings.toJson()));
  }
}