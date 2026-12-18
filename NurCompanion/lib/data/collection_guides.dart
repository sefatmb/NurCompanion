import 'package:flutter/material.dart';

import '../screens/collection_guide_screen.dart';

// Helpers for the reference links
GuideReference _quran(int surah, String ayahs) =>
    GuideReference('Quran $surah:$ayahs', 'https://quran.com/$surah/${ayahs.split('-').first}');
GuideReference _hadith(String label, String path) =>
    GuideReference(label, 'https://sunnah.com/$path');

// ===================================================================
// 1. PILLARS OF ISLAM & IMAN
// ===================================================================
final CollectionGuide _pillarsBase = CollectionGuide(
  title: 'Pillars of Islam & Iman',
  subtitle: 'The 5 pillars of Islam and 6 articles of faith',
  fallbackIcon: Icons.account_balance_outlined,
  svgIcon: 'assets/icons/mosque.svg',
  intro:
      'Islam is built on five pillars, and faith (iman) rests on six beliefs. '
      'Together with ihsan, the Prophet ﷺ called them "your religion" when '
      'Jibril (as) came to teach the companions.',
  sections: [
    GuideSection(
      heading: 'The 5 Pillars of Islam',
      intro: 'The actions every Muslim builds their life on.',
      items: [
        GuideItem(
          title: 'Shahadah',
          subtitle: 'The testimony of faith',
          arabic: 'أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللَّهِ',
          body:
              'To bear witness that there is no god worthy of worship except Allah, '
              'and that Muhammad ﷺ is the Messenger of Allah. It is the door into Islam.',
        ),
        GuideItem(
          title: 'Salah',
          subtitle: 'The five daily prayers',
          body:
              'Fajr, Dhuhr, Asr, Maghrib and Isha, prayed at their times every day. '
              'It is the first deed a person will be asked about.',
        ),
        GuideItem(
          title: 'Zakah',
          subtitle: 'Giving to those in need',
          body:
              'Each year, 2.5% of savings above a minimum amount (nisab), held for a full '
              'lunar year, is given to the groups Allah named, such as the poor and the needy.',
        ),
        GuideItem(
          title: 'Sawm',
          subtitle: 'Fasting in Ramadan',
          body:
              'No food, drink or marital relations from dawn until sunset during the month '
              'of Ramadan, so that you may gain taqwa (mindfulness of Allah).',
        ),
        GuideItem(
          title: 'Hajj',
          subtitle: 'Pilgrimage to Makkah',
          body:
              'Once in a lifetime for every adult Muslim who is physically and financially able.',
        ),
      ],
    ),
    GuideSection(
      heading: 'The 6 Articles of Faith (Iman)',
      intro: 'What every Muslim believes in the heart.',
      items: [
        GuideItem(
          title: 'Belief in Allah',
          body: 'That He is One, with no partner, and He alone deserves worship.',
        ),
        GuideItem(
          title: 'Belief in the Angels',
          body:
              'Created from light, they obey Allah and never disobey Him, such as Jibril, '
              'who brought the revelation.',
        ),
        GuideItem(
          title: 'Belief in the Books',
          body:
              'The Books Allah revealed, including the Tawrah, the Zabur, the Injil and the '
              'Quran, which is the final and preserved Book.',
        ),
        GuideItem(
          title: 'Belief in the Messengers',
          body:
              'All the prophets Allah sent, from Adam (as) to Muhammad ﷺ, the last of them.',
        ),
        GuideItem(
          title: 'Belief in the Last Day',
          body:
              'The Day of Resurrection, when everyone is raised, judged for their deeds, '
              'and rewarded or punished.',
        ),
        GuideItem(
          title: 'Belief in Divine Decree (Qadr)',
          body:
              'That everything, good and bad, happens by the knowledge and will of Allah.',
        ),
      ],
    ),
    GuideSection(
      heading: 'Ihsan',
      items: [
        GuideItem(
          title: 'Excellence in worship',
          body:
              'The highest level of faith: to worship Allah as though you see Him, and '
              'although you do not see Him, He sees you.',
        ),
      ],
    ),
  ],
);

// References are added here so the lists above stay easy to read.
final CollectionGuide pillarsGuide = _withRefs(_pillarsBase, {
  'Shahadah': [_hadith('Sahih al-Bukhari 8', 'bukhari:8')],
  'Salah': [_quran(2, '43'), _hadith('Sahih al-Bukhari 8', 'bukhari:8')],
  'Zakah': [_quran(9, '60')],
  'Sawm': [_quran(2, '183-185')],
  'Hajj': [_quran(3, '97')],
  'Belief in Allah': [_quran(112, '1-4')],
  'Belief in the Angels': [_quran(66, '6')],
  'Belief in the Books': [_quran(4, '136')],
  'Belief in the Messengers': [_quran(2, '285'), _quran(33, '40')],
  'Belief in the Last Day': [_quran(99, '6-8')],
  'Belief in Divine Decree (Qadr)': [_quran(54, '49'), _hadith('Sahih Muslim 8', 'muslim:8a')],
  'Excellence in worship': [_hadith('Sahih Muslim 8', 'muslim:8a')],
});

// ===================================================================
// 2. HOW TO PERFORM WUDU
// ===================================================================
final CollectionGuide wuduGuide = _withRefs(
  CollectionGuide(
    title: 'How to Perform Wudu',
    subtitle: 'Step by step, as the Prophet ﷺ did it',
    fallbackIcon: Icons.water_drop_outlined,
    intro:
        'Wudu (ablution) is needed before prayer and before touching the Quran. '
        'These steps follow the wudu of the Prophet ﷺ as his companion Uthman (ra) showed it.',
    sections: [
      GuideSection(
        heading: 'Before you start',
        items: [
          GuideItem(
            title: 'Make the intention',
            body: 'Intend in your heart that you are making wudu for Allah. It does not need to be said out loud.',
          ),
          GuideItem(
            title: 'Say Bismillah',
            arabic: 'بِسْمِ اللَّهِ',
            body: 'Begin in the name of Allah.',
          ),
        ],
      ),
      GuideSection(
        heading: 'The steps',
        items: [
          GuideItem(
            title: 'Wash your hands',
            subtitle: '3 times',
            body: 'Wash both hands up to the wrists, between the fingers too.',
          ),
          GuideItem(
            title: 'Rinse your mouth',
            subtitle: '3 times',
            body: 'Take water into your mouth with your right hand, swirl it and spit it out.',
          ),
          GuideItem(
            title: 'Rinse your nose',
            subtitle: '3 times',
            body: 'Sniff water gently into your nose with the right hand and blow it out with the left.',
          ),
          GuideItem(
            title: 'Wash your face',
            subtitle: '3 times',
            body: 'From the hairline to the chin, and from one ear to the other.',
          ),
          GuideItem(
            title: 'Wash your arms',
            subtitle: '3 times each, right arm first',
            body: 'From the fingertips up to and including the elbows.',
          ),
          GuideItem(
            title: 'Wipe your head',
            subtitle: 'Once',
            body:
                'With wet hands, wipe from the front of the head to the back and return. '
                'Then wipe the inside of the ears with your index fingers and the back with your thumbs.',
          ),
          GuideItem(
            title: 'Wash your feet',
            subtitle: '3 times each, right foot first',
            body: 'Up to and including the ankles, between the toes too.',
          ),
        ],
      ),
      GuideSection(
        heading: 'After wudu',
        items: [
          GuideItem(
            title: 'Say the testimony',
            arabic: 'أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
            body:
                'I bear witness that there is no god but Allah alone, with no partner, and I bear '
                'witness that Muhammad is His servant and Messenger.\n\n'
                'The Prophet ﷺ said that the eight gates of Paradise are opened for whoever says '
                'this after making wudu well, and they may enter by whichever gate they wish.',
          ),
        ],
      ),
      GuideSection(
        heading: 'What breaks wudu',
        intro:
            'The scholars agree on these. Schools differ on a few other things, so ask a local '
            'scholar if you are unsure.',
        items: [
          GuideItem(
            title: 'Using the toilet',
            body: 'Passing urine or stool, or anything else that comes out from the private parts.',
          ),
          GuideItem(
            title: 'Passing wind',
          ),
          GuideItem(
            title: 'Deep sleep',
            body: 'Sleep in which you lose awareness of what is around you.',
          ),
          GuideItem(
            title: 'Losing consciousness',
            body: 'Such as fainting.',
          ),
        ],
      ),
    ],
  ),
  {
    'Make the intention': [_hadith('Sahih al-Bukhari 1', 'bukhari:1')],
    'Wash your hands': [_hadith('Sahih al-Bukhari 159', 'bukhari:159')],
    'Rinse your mouth': [_hadith('Sahih al-Bukhari 159', 'bukhari:159')],
    'Rinse your nose': [_hadith('Sahih al-Bukhari 159', 'bukhari:159')],
    'Wash your face': [_quran(5, '6'), _hadith('Sahih al-Bukhari 159', 'bukhari:159')],
    'Wash your arms': [_quran(5, '6'), _hadith('Sahih al-Bukhari 159', 'bukhari:159')],
    'Wipe your head': [_quran(5, '6'), _hadith('Sahih al-Bukhari 159', 'bukhari:159')],
    'Wash your feet': [_quran(5, '6'), _hadith('Sahih al-Bukhari 159', 'bukhari:159')],
    'Say the testimony': [_hadith('Sahih Muslim 234', 'muslim:234a')],
    'Using the toilet': [_quran(5, '6')],
  },
);

// ===================================================================
// 3. PROPHETS IN THE QURAN
// ===================================================================
GuideItem _prophet(String name, String english, String arabic, String about) =>
    GuideItem(title: name, subtitle: english.isEmpty ? null : english, arabic: arabic, body: about);

final CollectionGuide prophetsGuide = _withRefs(
  CollectionGuide(
    title: 'Prophets in the Quran',
    subtitle: 'The 25 prophets named in the Quran',
    fallbackIcon: Icons.auto_stories_outlined,
    svgIcon: 'assets/icons/quran.svg',
    intro:
        'Allah sent prophets to every nation. The Quran mentions 25 of them by name, '
        'and believing in all of them is part of faith. Peace be upon them all.',
    sections: [
      GuideSection(
        items: [
          _prophet('Adam', '', 'آدَم', 'The first human and the first prophet. Allah taught him the names of all things.'),
          _prophet('Idris', 'Enoch', 'إِدْرِيس', 'A man of truth whom Allah raised to a high station.'),
          _prophet('Nuh', 'Noah', 'نُوح', 'Called his people to Allah for 950 years and built the Ark.'),
          _prophet('Hud', '', 'هُود', "Sent to the people of 'Ad. A surah of the Quran is named after him."),
          _prophet('Salih', '', 'صَالِح', 'Sent to the people of Thamud, with the she-camel as a sign from Allah.'),
          _prophet('Ibrahim', 'Abraham', 'إِبْرَاهِيم', 'The close friend (Khalil) of Allah, who built the Kaaba with his son Isma\'il.'),
          _prophet('Lut', 'Lot', 'لُوط', 'Believed in Ibrahim and was sent to warn a people who committed great sins.'),
          _prophet("Isma'il", 'Ishmael', 'إِسْمَاعِيل', 'Son of Ibrahim, who helped build the Kaaba. Allah praised him as true to his promise.'),
          _prophet('Ishaq', 'Isaac', 'إِسْحَاق', 'Son of Ibrahim, given to him as glad tidings in old age.'),
          _prophet("Ya'qub", 'Jacob', 'يَعْقُوب', 'Son of Ishaq and father of Yusuf. He told his sons to die only as Muslims.'),
          _prophet('Yusuf', 'Joseph', 'يُوسُف', 'His story, from the well to ruling in Egypt, is called "the best of stories".'),
          _prophet('Ayyub', 'Job', 'أَيُّوب', 'Known for his patience through long illness and loss.'),
          _prophet("Shu'ayb", '', 'شُعَيْب', 'Sent to Madyan, telling them to give full measure and weight and not to cheat.'),
          _prophet('Musa', 'Moses', 'مُوسَى', 'Allah spoke to him directly and gave him the Tawrah. He led his people out of Egypt.'),
          _prophet('Harun', 'Aaron', 'هَارُون', 'Brother of Musa, who helped him carry the message.'),
          _prophet('Dhul-Kifl', '', 'ذُو الْكِفْل', 'Counted by Allah among the patient and the righteous.'),
          _prophet('Dawud', 'David', 'دَاوُود', 'Given the Zabur (Psalms). Allah made iron soft for him.'),
          _prophet('Sulayman', 'Solomon', 'سُلَيْمَان', 'Son of Dawud. He understood the speech of birds and the wind was made to serve him.'),
          _prophet('Ilyas', 'Elijah', 'إِلْيَاس', 'Called his people to leave the idol Ba\'l and worship Allah alone.'),
          _prophet("Al-Yasa'", 'Elisha', 'الْيَسَع', 'Mentioned by Allah among the best of people.'),
          _prophet('Yunus', 'Jonah', 'يُونُس', 'Swallowed by a whale, he called on Allah from the darkness and was saved.'),
          _prophet('Zakariyya', 'Zechariah', 'زَكَرِيَّا', 'Prayed for a child in his old age, and Allah gave him Yahya.'),
          _prophet('Yahya', 'John', 'يَحْيَى', 'Given wisdom while still a child.'),
          _prophet("'Isa", 'Jesus', 'عِيسَى', 'Born to Maryam without a father, he spoke from the cradle and was given the Injil.'),
          _prophet('Muhammad ﷺ', 'The final Messenger', 'مُحَمَّد ﷺ', 'The Seal of the Prophets, sent as a mercy to all the worlds, to whom the Quran was revealed.'),
        ],
      ),
    ],
  ),
  {
    'Adam': [_quran(2, '31')],
    'Idris': [_quran(19, '56-57')],
    'Nuh': [_quran(29, '14'), _quran(11, '37')],
    'Hud': [_quran(11, '50')],
    'Salih': [_quran(11, '61'), _quran(7, '73')],
    'Ibrahim': [_quran(4, '125'), _quran(2, '127')],
    'Lut': [_quran(29, '26-28')],
    "Isma'il": [_quran(19, '54'), _quran(2, '127')],
    'Ishaq': [_quran(37, '112')],
    "Ya'qub": [_quran(2, '132-133')],
    'Yusuf': [_quran(12, '3')],
    'Ayyub': [_quran(21, '83-84'), _quran(38, '44')],
    "Shu'ayb": [_quran(11, '84-85')],
    'Musa': [_quran(4, '164'), _quran(2, '53')],
    'Harun': [_quran(20, '29-32')],
    'Dhul-Kifl': [_quran(21, '85-86')],
    'Dawud': [_quran(4, '163'), _quran(34, '10')],
    'Sulayman': [_quran(27, '16'), _quran(21, '81')],
    'Ilyas': [_quran(37, '123-125')],
    "Al-Yasa'": [_quran(38, '48')],
    'Yunus': [_quran(21, '87-88')],
    'Zakariyya': [_quran(19, '2-7')],
    'Yahya': [_quran(19, '12')],
    "'Isa": [_quran(19, '29-30'), _quran(5, '46')],
    'Muhammad ﷺ': [_quran(33, '40'), _quran(21, '107')],
  },
);

// ===================================================================
// 4. ISLAMIC MONTHS
// ===================================================================
final CollectionGuide monthsGuide = _withRefs(
  CollectionGuide(
    title: 'Islamic Months',
    subtitle: 'The 12 Hijri months and what each one holds',
    fallbackIcon: Icons.calendar_month_outlined,
    svgIcon: 'assets/icons/moon.svg',
    intro:
        'The Islamic (Hijri) year has 12 lunar months, and each begins with the new moon. '
        'Four of them are sacred: Muharram, Rajab, Dhul-Qa\'dah and Dhul-Hijjah.',
    sections: [
      GuideSection(
        items: [
          GuideItem(
            title: 'Muharram',
            subtitle: 'Sacred month',
            arabic: 'مُحَرَّم',
            body:
                'The first month of the year. The best voluntary fasting after Ramadan is in '
                "Muharram. Fasting 'Ashura (the 10th) expiates the sins of the previous year.",
          ),
          GuideItem(
            title: 'Safar',
            arabic: 'صَفَر',
            body:
                'No special acts of worship. The Prophet ﷺ rejected the old belief that Safar '
                'brings bad luck.',
          ),
          GuideItem(
            title: "Rabi' al-Awwal",
            arabic: 'رَبِيع الْأَوَّل',
            body:
                'The Prophet ﷺ was born in this month according to most historians, and he '
                'arrived in Madinah after the Hijrah in this month.',
          ),
          GuideItem(
            title: "Rabi' al-Akhir",
            arabic: 'رَبِيع الْآخِر',
            body: 'No special acts of worship are tied to this month.',
          ),
          GuideItem(
            title: 'Jumada al-Ula',
            arabic: 'جُمَادَى الْأُولَى',
            body: 'No special acts of worship are tied to this month.',
          ),
          GuideItem(
            title: 'Jumada al-Akhirah',
            arabic: 'جُمَادَى الْآخِرَة',
            body: 'No special acts of worship are tied to this month.',
          ),
          GuideItem(
            title: 'Rajab',
            subtitle: 'Sacred month',
            arabic: 'رَجَب',
            body: 'One of the four sacred months, in which wrongdoing is even more serious.',
          ),
          GuideItem(
            title: "Sha'ban",
            arabic: 'شَعْبَان',
            body:
                'Outside Ramadan, the Prophet ﷺ fasted more in Sha\'ban than in any other month. '
                'A time to prepare for Ramadan.',
          ),
          GuideItem(
            title: 'Ramadan',
            subtitle: 'Month of fasting',
            arabic: 'رَمَضَان',
            body:
                'Fasting is obligatory and the Quran was revealed in this month. Laylat al-Qadr, '
                'better than a thousand months, is in its last ten nights, most likely the odd ones.',
          ),
          GuideItem(
            title: 'Shawwal',
            arabic: 'شَوَّال',
            body:
                'Eid al-Fitr is on the 1st. Fasting six days of Shawwal after Ramadan brings the '
                'reward of fasting the whole year.',
          ),
          GuideItem(
            title: "Dhul-Qa'dah",
            subtitle: 'Sacred month',
            arabic: 'ذُو الْقَعْدَة',
            body: 'One of the four sacred months, and one of the months of Hajj.',
          ),
          GuideItem(
            title: 'Dhul-Hijjah',
            subtitle: 'Sacred month · Hajj',
            arabic: 'ذُو الْحِجَّة',
            body:
                'The month of Hajj. Good deeds in its first ten days are the most beloved to Allah. '
                'Fasting the Day of Arafah (the 9th) expiates the sins of the previous and coming '
                'year, and Eid al-Adha is on the 10th.',
          ),
        ],
      ),
    ],
  ),
  {
    'Muharram': [
      _quran(9, '36'),
      _hadith('Sahih Muslim 1163', 'muslim:1163a'),
      _hadith('Sahih Muslim 1162', 'muslim:1162b'),
    ],
    'Safar': [_hadith('Sahih al-Bukhari 5757', 'bukhari:5757')],
    'Rajab': [_quran(9, '36'), _hadith('Sahih al-Bukhari 3197', 'bukhari:3197')],
    "Sha'ban": [_hadith('Sahih al-Bukhari 1969', 'bukhari:1969')],
    'Ramadan': [
      _quran(2, '185'),
      _quran(97, '1-3'),
      _hadith('Sahih al-Bukhari 2017', 'bukhari:2017'),
    ],
    'Shawwal': [_hadith('Sahih Muslim 1164', 'muslim:1164a')],
    "Dhul-Qa'dah": [_quran(2, '197'), _hadith('Sahih al-Bukhari 3197', 'bukhari:3197')],
    'Dhul-Hijjah': [
      _hadith('Sahih al-Bukhari 969', 'bukhari:969'),
      _hadith('Sahih Muslim 1162', 'muslim:1162b'),
    ],
  },
);

// ===================================================================
// helper: attach references to items by title
// ===================================================================
CollectionGuide _withRefs(CollectionGuide g, Map<String, List<GuideReference>> refs) {
  final used = <String>{};
  final guide = CollectionGuide(
    title: g.title,
    subtitle: g.subtitle,
    fallbackIcon: g.fallbackIcon,
    svgIcon: g.svgIcon,
    intro: g.intro,
    numbered: g.numbered,
    sections: [
      for (final s in g.sections)
        GuideSection(
          heading: s.heading,
          intro: s.intro,
          items: [
            for (final i in s.items)
              GuideItem(
                title: i.title,
                subtitle: i.subtitle,
                arabic: i.arabic,
                body: i.body,
                bullets: i.bullets,
                references: [
                  ...i.references,
                  ...?(() {
                    final r = refs[i.title];
                    if (r != null) used.add(i.title);
                    return r;
                  })(),
                ],
              ),
          ],
        ),
    ],
  );
  assert(used.length == refs.length,
      'Reference titles not found in ${g.title}: ${refs.keys.toSet().difference(used)}');
  return guide;
}
