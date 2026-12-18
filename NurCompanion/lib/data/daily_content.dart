import 'package:hijri/hijri_calendar.dart';

/// Number of whole days since 1 Jan 2000 (local date). Every "of the day"
/// card uses this, so all of them change together at midnight.
int dayNumber([DateTime? now]) {
  final d = now ?? DateTime.now();
  return DateTime.utc(d.year, d.month, d.day)
      .difference(DateTime.utc(2000, 1, 1))
      .inDays;
}

/// Picks today's item from a list of [length] items. [offset] keeps the
/// different cards from moving in lockstep.
int pickForToday(int length, {int offset = 0, DateTime? now}) =>
    (dayNumber(now) + offset) % length;

// ===================================================================
// AYAH OF THE DAY: short verses that read well on their own
// (surah, ayah). The text comes from the Quran data in the app.
// ===================================================================
const List<(int, int)> dailyAyahs = [
  (2, 152), (2, 153), (2, 186), (2, 201), (2, 286),
  (3, 8), (3, 139), (3, 173), (3, 190), (6, 162),
  (7, 56), (9, 51), (12, 87), (13, 28), (14, 7),
  (15, 99), (16, 97), (16, 128), (18, 10), (20, 114),
  (21, 87), (25, 63), (28, 24), (29, 45), (29, 69),
  (30, 21), (33, 41), (35, 15), (39, 53), (40, 60),
  (42, 30), (49, 10), (49, 13), (50, 16), (51, 56),
  (55, 13), (59, 18), (64, 11), (65, 3), (67, 2),
  (93, 5), (94, 5), (94, 6), (1, 5), (8, 46),
  (17, 24), (23, 1), (24, 35), (39, 10), (112, 1),
];

// ===================================================================
// HADITH OF THE DAY: short authentic hadith (meaning in English)
// ===================================================================
class DailyHadith {
  const DailyHadith(this.text, this.narrator, this.reference, this.path);

  final String text;
  final String narrator;
  final String reference; // e.g. 'Sahih al-Bukhari 1'
  final String path; // sunnah.com path, e.g. 'bukhari:1'

  String get url => 'https://sunnah.com/$path';
}

const List<DailyHadith> dailyHadiths = [
  DailyHadith('Actions are only by intentions, and every person will have only what they intended.',
      "'Umar ibn al-Khattab", 'Sahih al-Bukhari 1', 'bukhari:1'),
  DailyHadith('The best of you are those who learn the Quran and teach it.',
      "'Uthman ibn 'Affan", 'Sahih al-Bukhari 5027', 'bukhari:5027'),
  DailyHadith('None of you truly believes until he loves for his brother what he loves for himself.',
      'Anas ibn Malik', 'Sahih al-Bukhari 13', 'bukhari:13'),
  DailyHadith('Whoever believes in Allah and the Last Day, let him speak good or stay silent.',
      'Abu Hurairah', 'Sahih al-Bukhari 6018', 'bukhari:6018'),
  DailyHadith('The strong one is not the one who overpowers others. The strong one is the one who controls himself when he is angry.',
      'Abu Hurairah', 'Sahih al-Bukhari 6114', 'bukhari:6114'),
  DailyHadith('Your smile in the face of your brother is charity.',
      'Abu Dharr', "Jami' at-Tirmidhi 1956 (hasan)", 'tirmidhi:1956'),
  DailyHadith('The deeds most beloved to Allah are those done consistently, even if they are small.',
      "'Aishah", 'Sahih al-Bukhari 6464', 'bukhari:6464'),
  DailyHadith('Allah does not look at your appearance or your wealth, but He looks at your hearts and your deeds.',
      'Abu Hurairah', 'Sahih Muslim 2564', 'muslim:2564c'),
  DailyHadith('Make things easy and do not make them difficult. Give good news and do not drive people away.',
      'Anas ibn Malik', 'Sahih al-Bukhari 69', 'bukhari:69'),
  DailyHadith('A good word is charity.',
      'Abu Hurairah', 'Sahih al-Bukhari 2989', 'bukhari:2989'),
  DailyHadith('Whoever relieves a believer of a hardship of this world, Allah will relieve him of a hardship on the Day of Resurrection.',
      'Abu Hurairah', 'Sahih Muslim 2699', 'muslim:2699a'),
  DailyHadith('Whoever takes a path seeking knowledge, Allah makes easy for him a path to Paradise.',
      'Abu Hurairah', 'Sahih Muslim 2699', 'muslim:2699a'),
  DailyHadith('Two phrases are light on the tongue, heavy on the scale and beloved to the Most Merciful: SubhanAllahi wa bihamdihi, SubhanAllahil-Azim.',
      'Abu Hurairah', 'Sahih al-Bukhari 6406', 'bukhari:6406'),
  DailyHadith('The best of you are those with the best character.',
      "'Abdullah ibn 'Amr", 'Sahih al-Bukhari 3559', 'bukhari:3559'),
  DailyHadith('Be in this world as if you were a stranger or a traveller.',
      "'Abdullah ibn 'Umar", 'Sahih al-Bukhari 6416', 'bukhari:6416'),
  DailyHadith('A Muslim is the one from whose tongue and hand other Muslims are safe.',
      "'Abdullah ibn 'Amr", 'Sahih al-Bukhari 10', 'bukhari:10'),
  DailyHadith('Allah is gentle and loves gentleness in all matters.',
      "'Aishah", 'Sahih al-Bukhari 6927', 'bukhari:6927'),
  DailyHadith('Whoever does not thank people has not thanked Allah.',
      'Abu Hurairah', "Jami' at-Tirmidhi 1954", 'tirmidhi:1954'),
  DailyHadith('The religion is sincerity: to Allah, His Book, His Messenger, the leaders of the Muslims and all the Muslims.',
      'Tamim ad-Dari', 'Sahih Muslim 55', 'muslim:55a'),
  DailyHadith('Do not belittle any good deed, even meeting your brother with a cheerful face.',
      'Abu Dharr', 'Sahih Muslim 2626', 'muslim:2626'),
];

// ===================================================================
// ISLAMIC DATES: countdown to the next important days
// ===================================================================
class IslamicEvent {
  const IslamicEvent(this.hMonth, this.hDay, this.name, this.note);

  final int hMonth;
  final int hDay;
  final String name;
  final String note;
}

const List<IslamicEvent> islamicEvents = [
  IslamicEvent(1, 1, 'Islamic New Year', 'The first day of Muharram'),
  IslamicEvent(1, 10, "Day of 'Ashura", 'Fasting it expiates the sins of the previous year'),
  IslamicEvent(9, 1, 'Ramadan begins', 'The month of fasting and the Quran'),
  IslamicEvent(9, 21, 'Last ten nights of Ramadan', 'Seek Laylat al-Qadr in the odd nights'),
  IslamicEvent(10, 1, 'Eid al-Fitr', 'Celebrating the end of Ramadan'),
  IslamicEvent(12, 1, 'First ten days of Dhul-Hijjah', 'The best days of the year for good deeds'),
  IslamicEvent(12, 9, 'Day of Arafah', 'Fasting it expiates the sins of two years'),
  IslamicEvent(12, 10, 'Eid al-Adha', 'The Eid of sacrifice'),
];

class UpcomingEvent {
  const UpcomingEvent(this.event, this.date, this.hijriYear, this.daysAway);

  final IslamicEvent event;
  final DateTime date;
  final int hijriYear;
  final int daysAway; // 0 = today
}

/// The next [count] events, looking up to about 13 months ahead.
/// Dates are calculated; the local moon sighting can move them by a day.
List<UpcomingEvent> upcomingIslamicEvents({int count = 3, DateTime? from}) {
  final now = from ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final found = <UpcomingEvent>[];
  for (var i = 0; i <= 400 && found.length < count; i++) {
    // noon avoids any daylight-saving edge cases
    final day = DateTime(today.year, today.month, today.day + i, 12);
    final h = HijriCalendar.fromDate(day);
    for (final e in islamicEvents) {
      if (e.hMonth == h.hMonth && e.hDay == h.hDay) {
        found.add(UpcomingEvent(e, day, h.hYear, i));
      }
    }
  }
  return found;
}
