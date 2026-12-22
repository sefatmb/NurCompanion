import 'package:flutter_test/flutter_test.dart';
import 'package:nur_companion/data/nearby_masjids.dart';
import 'package:nur_companion/db/masjid_queries.dart';

int minutes(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

void main() {
  final estimated = [
    for (final seed in [...nearbyMasjids, ...moreNearbyMasjids])
      MasjidQueries.withEstimatedTimes(seed.toMasjid()),
  ];

  test('every time is on a 5-minute step and within 10 minutes of Ashulia', () {
    for (final m in estimated) {
      final times = [m.fajr, m.dhuhr, m.asr, m.maghrib, m.isha];
      for (var i = 0; i < 5; i++) {
        expect(minutes(times[i]) % 5, 0, reason: '${m.name}: ${times[i]}');
        final gap = (minutes(times[i]) - minutes(referenceJamaat[i])).abs();
        expect(gap, lessThanOrEqualTo(10), reason: '${m.name}: ${times[i]}');
      }
    }
  });

  test('no masjid is listed twice and each has a map link', () {
    final all = [...nearbyMasjids, ...moreNearbyMasjids];
    final names = all.map((s) => s.name.toLowerCase()).toSet();
    expect(names.length, all.length);
    expect(names, isNot(contains(referenceMasjidName.toLowerCase())));
    for (final s in all) {
      expect(s.mapsUrl, startsWith('https://www.google.com/maps/'));
    }
  });

  test('each prayer only has the allowed times', () {
    for (final m in estimated) {
      expect(['05:45', '05:50'], contains(m.fajr), reason: m.name);
      expect(m.dhuhr, '13:15', reason: m.name);
      expect(['16:00', '16:05', '16:10'], contains(m.asr), reason: m.name);
      expect(['17:25', '17:30'], contains(m.maghrib), reason: m.name);
      expect(['19:45', '19:50', '19:55'], contains(m.isha), reason: m.name);
      expect(m.jumuah, '13:30', reason: m.name);
    }
  });

  test('a time the user set is kept', () {
    final m = estimated.first.withUserTime(0, '05:40');
    final again = MasjidQueries.withEstimatedTimes(m);
    expect(again.fajr, '05:40');
    expect(again.dhuhr, '13:15');
  });

  test('the Ashulia masjid keeps its real times', () {
    final m = referenceMasjid();
    expect(m.name, 'Ashulia Bazar Kendrio Jame Masjid');
    expect(
      [m.fajr, m.dhuhr, m.asr, m.maghrib, m.isha, m.jumuah],
      ['05:50', '13:15', '16:00', '17:25', '19:50', '13:30'],
    );
    expect(m.isEstimated, isFalse);
  });
}
