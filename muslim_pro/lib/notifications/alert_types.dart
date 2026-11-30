import 'package:intl/intl.dart';
import '../models/masjid_model.dart';
import 'alert_type.dart';
import 'alert_type_settings.dart';
import 'scheduled_alert.dart';

/// Alerts for the prayer times themselves, shifted by each prayer's offset.
/// On Fridays the Dhuhr alert is named "Jumu'ah/Dhuhr".
class WaqtAlertType extends AlertType {
  @override
  String get id => AlertTypeIds.waqt;

  @override
  List<String> get items => AlertItems.prayers;

  @override
  List<ScheduledAlert> build(
    DateTime day,
    AlertTypeSettings settings,
    AlertContext ctx,
  ) {
    final times = ctx.prayerTimes(day);
    final alerts = <ScheduledAlert>[];

    for (final item in AlertItems.prayers) {
      if (!settings.isOn(item)) continue;
      final label = AlertItems.label[item]!;
      final base = times[label];
      if (base == null) continue;

      // Jumu'ah replaces Dhuhr on Fridays and starts at the same time.
      final name = (item == 'dhuhr' && day.weekday == DateTime.friday)
          ? "Jumu'ah/Dhuhr"
          : label;

      final m = settings.minutesFor(item);
      alerts.add(ScheduledAlert(
        key: '${id}_${item}_${dateKey(day)}',
        title: '$name prayer',
        body: m == 0 ? "It's time for $name" : offsetText(name, m),
        time: base.subtract(Duration(minutes: m)),
        sound: settings.soundFor(item),
      ));
    }
    return alerts;
  }
}

/// Alerts before the selected masjid's jamaat. Falls back to the prayer
/// time when there is no masjid. Dhuhr jamaat never rings on Fridays,
/// because Jumu'ah replaces it. The masjid's Jumu'ah time has its own
/// 'jumuah' item, which only fires on Fridays.
class JamaatAlertType extends AlertType {
  @override
  String get id => AlertTypeIds.jamaat;

  @override
  List<String> get items => [...AlertItems.prayers, 'jumuah'];

  @override
  List<ScheduledAlert> build(
    DateTime day,
    AlertTypeSettings settings,
    AlertContext ctx,
  ) {
    final times = ctx.prayerTimes(day);
    final masjid = ctx.masjid;
    final isFriday = day.weekday == DateTime.friday;
    final alerts = <ScheduledAlert>[];

    for (final item in AlertItems.prayers) {
      if (!settings.isOn(item)) continue;
      // Dhuhr jamaat doesn't happen on Fridays: Jumu'ah replaces it.
      if (item == 'dhuhr' && isFriday) continue;

      final label = AlertItems.label[item]!;
      var base = times[label];
      if (base == null) continue;

      var usedMasjid = false;
      if (masjid != null) {
        String? hhmm;
        for (final e in masjid.dailyJamaat) {
          if (e.key == label) hhmm = e.value;
        }
        if (hhmm != null) {
          final t = Masjid.decode(hhmm);
          base = DateTime(day.year, day.month, day.day, t.hour, t.minute);
          usedMasjid = true;
        }
      }

      final m = settings.minutesFor(item);
      final String title;
      final String body;
      if (usedMasjid) {
        title = '$label jamaat';
        final lead = m == 0
            ? "It's time for $label jamaat"
            : offsetText('$label jamaat', m);
        body = '$lead at ${masjid!.name} (${DateFormat.jm().format(base)})';
      } else {
        title = '$label prayer';
        body = m == 0 ? "It's time for $label" : offsetText(label, m);
      }

      alerts.add(ScheduledAlert(
        key: '${id}_${item}_${dateKey(day)}',
        title: title,
        body: body,
        time: base.subtract(Duration(minutes: m)),
        sound: settings.soundFor(item),
      ));
    }

    // Jumu'ah: Fridays only, and only if the masjid has a Jumu'ah time.
    final jumuah = masjid?.jumuah;
    if (isFriday && jumuah != null && settings.isOn('jumuah')) {
      final t = Masjid.decode(jumuah);
      final base = DateTime(day.year, day.month, day.day, t.hour, t.minute);
      final m = settings.minutesFor('jumuah');
      const name = "Jumu'ah jamaat";
      final lead = m == 0 ? "It's time for $name" : offsetText(name, m);
      alerts.add(ScheduledAlert(
        key: '${id}_jumuah_${dateKey(day)}',
        title: name,
        body: '$lead at ${masjid!.name} (${DateFormat.jm().format(base)})',
        time: base.subtract(Duration(minutes: m)),
        sound: settings.soundFor('jumuah'),
      ));
    }
    return alerts;
  }
}

/// A single alert tied to one prayer time (Sehri = Fajr, Iftar = Maghrib).
class PrayerLinkedAlertType extends AlertType {
  PrayerLinkedAlertType({
    required this.id,
    required this.itemId,
    required this.sourcePrayer,
    required this.title,
    required this.nowBody,
    required this.offsetName,
  });

  @override
  final String id;
  final String itemId;
  final String sourcePrayer; // key in the prayer times map, e.g. 'Fajr'
  final String title;
  final String nowBody;
  final String offsetName;

  @override
  List<String> get items => [itemId];

  @override
  List<ScheduledAlert> build(
    DateTime day,
    AlertTypeSettings settings,
    AlertContext ctx,
  ) {
    if (!settings.isOn(itemId)) return const [];
    final base = ctx.prayerTimes(day)[sourcePrayer];
    if (base == null) return const [];

    final m = settings.minutesFor(itemId);
    return [
      ScheduledAlert(
        key: '${id}_${itemId}_${dateKey(day)}',
        title: title,
        body: m == 0 ? nowBody : offsetText(offsetName, m),
        time: base.subtract(Duration(minutes: m)),
        sound: settings.soundFor(itemId),
      ),
    ];
  }
}