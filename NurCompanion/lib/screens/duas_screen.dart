import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/nur_ui.dart';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/athkar_model.dart';
import '../widgets/arabic_text.dart';
import '../widgets/arabic_font_picker.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF16968A);
const Color _cream = Color(0xFFF4F8F7);
const Color _textDark = Color(0xFF1E2A29);

// ===================================================================
// ICONS
// To change an svg, edit the path on that line. Without an svg path,
// the Material icon is used.
// ===================================================================
class _AppIcon {
  const _AppIcon(this.fallback, {this.svg});

  final IconData fallback;
  final String? svg;
}

const _AppIcon _backIcon = _AppIcon(
  Icons.arrow_back,
  svg: 'assets/icons/back.svg',
);
const _AppIcon _fontIcon = _AppIcon(
  Icons.text_fields,
  svg: 'assets/icons/font.svg',
);
const _AppIcon _prevIcon = _AppIcon(
  Icons.arrow_back,
  svg: 'assets/icons/back.svg',
);
const _AppIcon _nextIcon = _AppIcon(
  Icons.arrow_forward,
  svg: 'assets/icons/front.svg',
);

/// Draws the svg if the icon has one, otherwise the Material fallback.
Widget _iconWidget(
  _AppIcon icon, {
  required double size,
  required Color color,
}) {
  final svg = icon.svg;
  if (svg == null) {
    return Icon(icon.fallback, size: size, color: color);
  }
  return SvgPicture.asset(
    svg,
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}

/// The headings on the Duas pages, in order (shared by the list and the
/// reader, so both always match).
const List<String> duaSections = [
  'Daily Routine',
  'Masjid & Worship',
  'Forgiveness & Remembrance',
  'Food & Drink',
  'Family & Others',
  'Weather & Travel',
  'Health & Protection',
];

/// Which heading each dua (by id) belongs to.
const Map<String, String> duaCategoryById = {
  '1': 'Weather & Travel',
  '2': 'Weather & Travel',
  '3': 'Food & Drink',
  '4': 'Food & Drink',
  '5': 'Health & Protection',
  '6': 'Daily Routine',
  '7': 'Daily Routine',
  '8': 'Daily Routine',
  '9': 'Health & Protection',
  '10': 'Daily Routine',
  '11': 'Daily Routine',
  '12': 'Masjid & Worship',
  '13': 'Masjid & Worship',
  '14': 'Health & Protection',
  '15': 'Health & Protection',
  '16': 'Daily Routine',
  '17': 'Daily Routine',
  '18': 'Masjid & Worship',
  '19': 'Masjid & Worship',
  '20': 'Masjid & Worship',
  '21': 'Health & Protection',
  '22': 'Weather & Travel',
  '23': 'Daily Routine',
  '24': 'Daily Routine',
  '25': 'Food & Drink',
  '26': 'Health & Protection',
  '27': 'Health & Protection',
  '28': 'Weather & Travel',
  '29': 'Daily Routine',
  '30': 'Masjid & Worship',
  '31': 'Masjid & Worship',
  '32': 'Forgiveness & Remembrance',
  '33': 'Forgiveness & Remembrance',
  '34': 'Forgiveness & Remembrance',
  '35': 'Forgiveness & Remembrance',
  '36': 'Forgiveness & Remembrance',
  '37': 'Masjid & Worship',
  '38': 'Weather & Travel',
  '39': 'Health & Protection',
  '40': 'Health & Protection',
  '41': 'Health & Protection',
  '42': 'Health & Protection',
  '43': 'Health & Protection',
  '44': 'Health & Protection',
  '45': 'Family & Others',
  '46': 'Family & Others',
  '47': 'Family & Others',
  '48': 'Family & Others',
  '50': 'Forgiveness & Remembrance',
};

/// All duas shown on the Duas screen (a fresh list each call, since the
/// counters inside are changed while reading). Also used by Discover.
List<Athkar> allDuas() => [
  Athkar(
    id: '1',
    duaName: "Dua during thunder",
    textArabic: '''سُبْـحانَ الّذي يُسَبِّـحُ الـرَّعْدُ بِحَمْـدِهِ وَالملائِكـةُ مِنْ خيـفَته''',
    transliteration: "Subḥāna ‘l-ladhī yusabbiḥur-ra`du bi ḥamdihiwa ‘l-malā'ikatu min khīfatih.",
    translation:
        'Glory is to Him Whom thunder and angels glorify due to fear of Him.',
  ),
  Athkar(
    id: '2',
    duaName: "Dua for travelling",
    textArabic: 'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ،',
    transliteration: "Allahu akbar, Allahu akbar, Allahu akbar, subhanal-lathee sakhkhara lana hatha wama kunna lahu muqrineen, wa-inna ila rabbina lamunqaliboon.",
    translation: 'Allah is the greatest, Allah is the greatest, Allah is the greatest, How perfect He is, The One Who has placed this (transport) at our service, and we ourselves would not have been capable of that, and to our Lord is our final destiny.',
  ),
  Athkar(
    id: '3',
    duaName: "Dua before eating food",
    textArabic: 'بسم الله وعلى بركة الله',
    transliteration: "Bismillahi wa'ala barakatillah",
    translation: 'In the name of Allah and with the blessings of Allah',
  ),
  Athkar(
    id: '4',
    duaName: "Dua after eating food",
    textArabic: 'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مِنَ الْمُسْلِمِينَ',
    transliteration:
        "Alhamdulillahil-ladhi at’amana wa saqana, wa ja’alana minal muslimin",
    translation: 'Praise be to Allah who has provided us with food and drink and made us among those who submit to Him.',
  ),
  Athkar(
    id: '5',
    duaName: "When visiting the sick",
    textArabic: 'لَا بَأْسَ طَهُورٌ إِنْ شَاءَ اللَّهُ',
    transliteration: "Lā ba'sa ṭahūrun in shā' Allāh",
    translation:
        'Do not worry, it will be a purification (for you), Allah willing',
  ),
  Athkar(
    id: '6',
    duaName: "When entering the toilet",
    textArabic:
        'اللَّهُـمَّ إِنِّيْ أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ',
    transliteration: "Allahumma innee A’uzu bika minal-khubuthi wal-khaba-ith",
    translation:
        'O Allah, I seek protection in you from the male and female shayateen',
  ),
  Athkar(
    id: '7',
    duaName: "When exiting the toilet",
    textArabic: 'غُفْرَانَكَ الْحَمْدُ لِلَّهِ الَّذِي أَذْهَبَ عَنِّي الْأَذٰى وَعَافَانِي',
    transliteration:
        "Ghufranaka Alhamdulillah illadhi adhhaba anni al-adha wa ‘aafaanee",
    translation: '(O Allah) I seek forgiveness and pardon from You. All Praise be to Allah, who has taken away from me discomfort and granted me relief',
  ),
  Athkar(
    id: '8',
    duaName: "Dua after sneezing",
    textArabic: 'الْحَمْدُ لِلَّهِ',
    transliteration: 'Alhamdulillah',
    translation: 'All praises and thanks are to Allah.',
  ),
  Athkar(
    id: '9',
    duaName: "Dua upon seeing someone in trial",
    textArabic: 'الْحَمْـدُ للهِ الّذي عافاني مِمّا ابْتَـلاكَ بِهِ، وَفَضَّلَـني عَلى كَثيـرٍ مِمَّنْ خَلَـقَ تَفْضـيلا',
    transliteration: 'Alhamdu lillaahil-lathee aafaanee mimmab-talaaka bihi wa fadhdhalanee aalaa katheerin mimman khalaqa tafdheela',
    translation: 'Praise is to Allah Who has spared me what He has afflicted you with, and preferred me greatly above much of what He has created.',
  ),
  Athkar(
    id: '10',
    duaName: "Dua for entering the house",
    textArabic: 'بِسْمِ اللَّهِ وَلَجْنَا، وَبِسْمِ اللَّهِ خَرَجْنَا، وَعَلَى رَبِّنَا تَوَكَّلْنَا',
    transliteration: 'Bismillāhi walajnā, wa bismillāhi kharajnā, wa ‘alā Rabbinā tawakkalnā',
    translation: 'In the Name of Allah we enter, in the Name of Allah we leave, and upon our Lord we depend.',
  ),
  Athkar(
    id: '11',
    duaName: "Dua for leaving the house",
    textArabic: 'بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    transliteration: 'Bismillāhi, tawakkaltu ‘alallāhi, wa lā ḥawla wa lā quwwata illā billāh',
    translation: 'In the Name of Allah, I have placed my trust in Allah; there is no might and no power except by Allah',
  ),
  Athkar(
    id: '12',
    duaName: "Dua during the call to prayer(Adhan)",
    textArabic: '''اَللّٰهُمَّ رَبَّ هٰذِهِ الدَّعْوَةِ التَّامَّةِ وَالصَّلَاةِ الْقَائِمَةِ ، آتِ مُحَمَّدًا الْوَسِيْلَةَ وَالْفَضِيْلَةَ ، وَابْعَثْهُ مَقَامًا مَّحْمُوْدًا الَّذِيْ وَعَدْتَّهُ''',
    transliteration: 'Allāhumma rabba hādhi-hi-d-dʿawati-t-tāmmati wa-ṣ-ṣalāti-l-qāimah, āti Muḥammadani-l-wasīlata wa-l-faḍīlah, wa-b-ʿath-hu maqāma-m-maḥmūdani-l-ladhī wa ʿadtah.',
    translation: 'O Allah, Lord of this perfect call and established prayer, grant Muhammad the status (a unique lofty status in Paradise) and pre-eminence, and resurrect him to the praiseworthy station that You have promised him.',
  ),
  Athkar(
    id: '13',
    duaName: "Dua for doubts in faith",
    textArabic: 'أَعُوذُ بِٱللَّهِ مِنَ ٱلشَّيۡطَٰنِ ٱلرَّجِيمِ',
    transliteration: 'Auzubillah minash shaitan rajeem',
    translation: 'I seek refuge in Allah from satan the evil.',
  ),
  Athkar(
    id: '14',
    duaName: "Dua for difficult matters",
    textArabic: '''اللَّهُمَّ لَا سَهْلَ إِلَّا مَا جَعَلْتَهُ سَهْلًا، وَأَنْتَ تَجْعَلُ الْحَزْنَ إِذَا شِئْتَ سَهْلًا''',
    transliteration: 'Allāhumma lā saḥla illā ma ja`altahu saḥla wa anta taj`alul-ḥazna idhā shi`ta saḥla.',
    translation: 'O Allah, there is no ease other than what You make easy. If You please You ease sorrow.',
  ),
  Athkar(
    id: '15',
    duaName: "Dua after hearing bad news",
    textArabic: 'إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ',
    transliteration: 'Inna lillahi wa inna ilayhi raj`iun.',
    translation: 'Indeed, we belong to Allah and to Him we shall return.',
  ),
  Athkar(
    id: '16',
    duaName: "Dua when waking up",
    textArabic: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
    transliteration:
        "Alḥamdulillāhil-ladhī aḥyānā ba'da mā amātanā wa ilayhin-nushūr.",
    translation: 'Praise is to Allah Who gives us life after He has caused us to die and to Him is the return.',
  ),
  Athkar(
    id: '17',
    duaName: "Dua before sleeping",
    textArabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
    transliteration: "Bismika Allāhumma amūtu wa aḥyā.",
    translation: 'In Your name, O Allah, I die and I live.',
  ),
  Athkar(
    id: '18',
    duaName: "Dua when entering the Masjid",
    textArabic: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
    transliteration: "Allāhummaf-taḥ lī abwāba raḥmatik.",
    translation: 'O Allah, open the gates of Your mercy for me.',
  ),
  Athkar(
    id: '19',
    duaName: "Dua when leaving the Masjid",
    textArabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
    transliteration: "Allāhumma innī as'aluka min faḍlik.",
    translation: 'O Allah, I ask You from Your bounty.',
  ),
  Athkar(
    id: '20',
    duaName: "Dua for seeking knowledge",
    textArabic: 'رَبِّ زِدْنِي عِلْمًا',
    transliteration: "Rabbi zidnī 'ilmā.",
    translation: 'My Lord, increase me in knowledge.',
  ),
  Athkar(
    id: '21',
    duaName: "Dua for parents",
    textArabic: 'رَّبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
    transliteration: "Rabbir-ḥamhumā kamā rabbayānī ṣaghīrā.",
    translation:
        'My Lord, have mercy upon them as they brought me up when I was small.',
  ),
  Athkar(
    id: '22',
    duaName: "Dua when it rains",
    textArabic: 'اللَّهُمَّ صَيِّبًا نَافِعًا',
    transliteration: "Allāhumma ṣayyiban nāfi'ā.",
    translation: 'O Allah, may it be a beneficial raincloud.',
  ),
  Athkar(
    id: '23',
    duaName: "Dua when looking in the mirror",
    textArabic: 'اللَّهُمَّ أَنْتَ حَسَّنْتَ خَلْقِي فَحَسِّنْ خُلُقِي',
    transliteration: "Allāhumma anta ḥassanta khalqī faḥassin khuluqī.",
    translation: 'O Allah, just as You have made my external form beautiful, make my character beautiful as well.',
  ),
  Athkar(
    id: '24',
    duaName: "Dua when wearing clothes",
    textArabic: 'الْحَمْدُ لِلَّهِ الَّذِي كَسَانِي هَذَا الثَّوْبَ وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
    transliteration: "Alḥamdulillāhil-ladhī kasānī hādhath-thawba wa razaqanīhi min ghayri ḥawlin minnī wa lā quwwah.",
    translation: 'Praise is to Allah Who has clothed me with this garment and provided it for me, with no power nor might from myself.',
  ),
  Athkar(
    id: '25',
    duaName: "Dua when breaking fast (Iftar)",
    textArabic: 'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
    transliteration:
        "Dhahabaẓ-ẓama'u wabtallatil-'urūqu, wa thabatal-ajru in shā' Allāh.",
    translation: 'The thirst is gone, the veins are moistened, and the reward is confirmed, if Allah wills.',
  ),
  Athkar(
    id: '26',
    duaName: "Dua for anxiety and sorrow",
    textArabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ',
    transliteration: "Allāhumma innī a'ūdhu bika minal-hammi wal-ḥazani, wal-'ajzi wal-kasal.",
    translation: 'O Allah, I seek refuge in You from anxiety and sorrow, and from weakness and laziness.',
  ),
  Athkar(
    id: '27',
    duaName: "Dua for protection from illness",
    textArabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْبَرَصِ وَالْجُنُونِ وَالْجُذَامِ وَمِنْ سَيِّئِ الْأَسْقَامِ',
    transliteration: "Allāhumma innī a'ūdhu bika minal-baraṣi wal-junūni wal-judhāmi wa min sayyi'il-asqām.",
    translation: 'O Allah, I seek refuge in You from leprosy, madness, elephantiasis, and evil diseases.',
  ),
  Athkar(
    id: '28',
    duaName: "Dua during a windstorm",
    textArabic:
        'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّهَا',
    transliteration:
        "Allāhumma innī as'aluka khayrahā, wa a'ūdhu bika min sharrihā.",
    translation: 'O Allah, I ask You for its good, and I seek refuge in You from its evil.',
  ),
  Athkar(
    id: '29',
    duaName: "Dua for someone who does good to you",
    textArabic: 'جَزَاكَ اللَّهُ خَيْرًا',
    transliteration: "Jazākallāhu khayrā.",
    translation: 'May Allah reward you with goodness.',
  ),
  Athkar(
    id: '30',
    duaName: "Dua for goodness in this world & Hereafter",
    textArabic: 'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
    transliteration: "Rabbanā ātinā fid-dunyā ḥasanatan wa fil-ākhirati ḥasanatan wa qinā 'adhāban-nār.",
    translation: 'Our Lord, grant us good in this world and good in the Hereafter, and protect us from the torment of the Fire.',
  ),
  Athkar(
    id: '31',
    duaName: 'Dua after making wudu',
    textArabic: 'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
    transliteration: 'Ash-hadu an lā ilāha illallāhu waḥdahu lā sharīka lah, wa ash-hadu anna Muḥammadan \'abduhu wa rasūluh.',
    translation: 'I bear witness that there is no god but Allah alone, with no partner, and I bear witness that Muhammad is His servant and Messenger.',
    source: 'Sahih Muslim 234',
    link: 'https://sunnah.com/muslim:234',
  ),
  Athkar(
    id: '32',
    duaName: 'The best way to ask forgiveness (Sayyid al-Istighfar)',
    textArabic: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَىٰ عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
    transliteration: 'Allāhumma anta rabbī lā ilāha illā ant, khalaqtanī wa ana \'abduk, wa ana \'alā \'ahdika wa wa\'dika mastaṭa\'t, a\'ūdhu bika min sharri mā ṣana\'t, abū\'u laka bini\'matika \'alayya, wa abū\'u bidhanbī faghfir lī, fa innahu lā yaghfirudh-dhunūba illā ant.',
    translation: 'O Allah, You are my Lord, there is no god but You. You created me and I am Your servant, and I keep Your covenant and promise as much as I can. I seek refuge in You from the evil of what I have done. I admit Your favour upon me and I admit my sin, so forgive me, for none forgives sins except You.',
    source: 'Sahih al-Bukhari 6306',
    link: 'https://sunnah.com/bukhari:6306',
  ),
  Athkar(
    id: '33',
    duaName: 'Asking Allah to forgive and accept repentance',
    textArabic: 'رَبِّ اغْفِرْ لِي وَتُبْ عَلَيَّ، إِنَّكَ أَنْتَ التَّوَّابُ الرَّحِيمُ',
    transliteration:
        'Rabbighfir lī wa tub \'alayya, innaka antat-Tawwābur-Raḥīm.',
    translation: 'My Lord, forgive me and accept my repentance, You are the Accepter of repentance, the Most Merciful.',
    source: 'Sunan Abi Dawud 1516',
    link: 'https://sunnah.com/abudawud:1516',
  ),
  Athkar(
    id: '34',
    duaName: 'Asking Allah for pardon (Laylatul Qadr)',
    textArabic: 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
    transliteration:
        'Allāhumma innaka \'afuwwun tuḥibbul-\'afwa fa\'fu \'annī.',
    translation: 'O Allah, You are the One who pardons and You love to pardon, so pardon me.',
    source: 'Jami\' at-Tirmidhi 3513',
    link: 'https://sunnah.com/tirmidhi:3513',
  ),
  Athkar(
    id: '35',
    duaName: 'Dua when angry',
    textArabic: 'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ',
    transliteration: 'A\'ūdhu billāhi minash-shayṭānir-rajīm.',
    translation: 'I seek refuge in Allah from Satan, the accursed.',
    source: 'Sahih al-Bukhari 3282',
    link: 'https://sunnah.com/bukhari:3282',
  ),
  Athkar(
    id: '36',
    duaName: 'When something pleases you',
    textArabic: 'مَا شَاءَ اللَّهُ لَا قُوَّةَ إِلَّا بِاللَّهِ',
    transliteration: 'Mā shā’Allāhu lā quwwata illā billāh.',
    translation:
        'This is what Allah has willed; there is no power except with Allah.',
    source: 'Qur\'an 18:39',
    link: 'https://quran.com/18/39',
  ),
  Athkar(
    id: '37',
    duaName: 'Dua for a firm heart in faith',
    textArabic: 'يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلَىٰ دِينِكَ',
    transliteration: 'Yā Muqallibal-qulūb, thabbit qalbī \'alā dīnik.',
    translation: 'O Turner of hearts, keep my heart firm upon Your religion.',
    source: 'Jami\' at-Tirmidhi 2140',
    link: 'https://sunnah.com/tirmidhi:2140',
  ),
  Athkar(
    id: '38',
    duaName: 'Dua upon seeing the new moon',
    textArabic: 'اللَّهُمَّ أَهِلَّهُ عَلَيْنَا بِالْيُمْنِ وَالْإِيمَانِ، وَالسَّلَامَةِ وَالْإِسْلَامِ، رَبِّي وَرَبُّكَ اللَّهُ',
    transliteration: 'Allāhumma ahillahu \'alaynā bil-yumni wal-īmān, was-salāmati wal-islām, rabbī wa rabbukallāh.',
    translation: 'O Allah, bring this moon upon us with blessing and faith, with safety and Islam. My Lord and your Lord is Allah.',
    source: 'Jami\' at-Tirmidhi 3451',
    link: 'https://sunnah.com/tirmidhi:3451',
  ),
  Athkar(
    id: '39',
    duaName: 'For protection from all harm (say 3 times)',
    textArabic: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
    transliteration: 'Bismillāhil-ladhī lā yaḍurru ma\'asmihi shay\'un fil-arḍi wa lā fis-samā’i wa huwas-Samī\'ul-\'Alīm.',
    translation: 'In the name of Allah, with whose name nothing on earth or in the heavens can cause harm, and He is the All-Hearing, the All-Knowing.',
    source: 'Sunan Abi Dawud 5088',
    link: 'https://sunnah.com/abudawud:5088',
    targetCount: 3,
  ),
  Athkar(
    id: '40',
    duaName: 'When feeling pain in the body',
    textArabic: 'بِسْمِ اللَّهِ (ثَلَاثًا)، أَعُوذُ بِاللَّهِ وَقُدْرَتِهِ مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ (سَبْعَ مَرَّاتٍ)',
    transliteration: 'Place your hand where it hurts and say: Bismillāh (3 times), then: A\'ūdhu billāhi wa qudratihi min sharri mā ajidu wa uḥādhir (7 times).',
    translation: 'In the name of Allah. I seek refuge in Allah and His power from the evil of what I feel and what I fear.',
    source: 'Sahih Muslim 2202',
    link: 'https://sunnah.com/muslim:2202',
    targetCount: 7,
  ),
  Athkar(
    id: '41',
    duaName: 'Asking for wellbeing in this life and the next',
    textArabic:
        'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ',
    transliteration:
        'Allāhumma innī as’alukal-\'āfiyata fid-dunyā wal-ākhirah.',
    translation:
        'O Allah, I ask You for wellbeing in this world and the Hereafter.',
    source: 'Sunan Abi Dawud 5074',
    link: 'https://sunnah.com/abudawud:5074',
  ),
  Athkar(
    id: '42',
    duaName: 'When afraid or under pressure',
    textArabic: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
    transliteration: 'Ḥasbunallāhu wa ni\'mal-wakīl.',
    translation:
        'Allah is sufficient for us, and He is the best Disposer of affairs.',
    source: 'Sahih al-Bukhari 4563',
    link: 'https://sunnah.com/bukhari:4563',
  ),
  Athkar(
    id: '43',
    duaName: 'Dua for relief from debt',
    textArabic: 'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ، وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
    transliteration: 'Allāhummakfinī biḥalālika \'an ḥarāmik, wa aghninī bifaḍlika \'amman siwāk.',
    translation: 'O Allah, let what is lawful suffice me instead of what is unlawful, and by Your grace make me independent of all besides You.',
    source: 'Jami\' at-Tirmidhi 3563',
    link: 'https://sunnah.com/tirmidhi:3563',
  ),
  Athkar(
    id: '44',
    duaName: 'Dua for patience and steadfastness',
    textArabic: 'رَبَّنَا أَفْرِغْ عَلَيْنَا صَبْرًا وَثَبِّتْ أَقْدَامَنَا وَانْصُرْنَا عَلَى الْقَوْمِ الْكَافِرِينَ',
    transliteration: 'Rabbanā afrigh \'alaynā ṣabran wa thabbit aqdāmanā wanṣurnā \'alal-qawmil-kāfirīn.',
    translation: 'Our Lord, pour patience upon us, make our steps firm and help us against the disbelieving people.',
    source: 'Qur\'an 2:250',
    link: 'https://quran.com/2/250',
  ),
  Athkar(
    id: '45',
    duaName: 'Dua for spouse and children',
    textArabic: 'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
    transliteration: 'Rabbanā hab lanā min azwājinā wa dhurriyyātinā qurrata a\'yunin waj\'alnā lil-muttaqīna imāmā.',
    translation: 'Our Lord, grant us from our spouses and children comfort to our eyes, and make us leaders of the righteous.',
    source: 'Qur\'an 25:74',
    link: 'https://quran.com/25/74',
  ),
  Athkar(
    id: '46',
    duaName: 'Congratulating a newly married person',
    textArabic: 'بَارَكَ اللَّهُ لَكَ، وَبَارَكَ عَلَيْكَ، وَجَمَعَ بَيْنَكُمَا فِي خَيْرٍ',
    transliteration:
        'Bārakallāhu lak, wa bāraka \'alayk, wa jama\'a baynakumā fī khayr.',
    translation: 'May Allah bless you, shower His blessings upon you, and join you both in goodness.',
    source: 'Sunan Abi Dawud 2130',
    link: 'https://sunnah.com/abudawud:2130',
  ),
  Athkar(
    id: '47',
    duaName: 'When visiting the graves',
    textArabic: 'السَّلَامُ عَلَيْكُمْ أَهْلَ الدِّيَارِ مِنَ الْمُؤْمِنِينَ وَالْمُسْلِمِينَ، وَإِنَّا إِنْ شَاءَ اللَّهُ بِكُمْ لَلَاحِقُونَ، أَسْأَلُ اللَّهَ لَنَا وَلَكُمُ الْعَافِيَةَ',
    transliteration: 'As-salāmu \'alaykum ahlad-diyāri minal-mu’minīna wal-muslimīn, wa innā in shā’Allāhu bikum lalāḥiqūn, as’alullāha lanā wa lakumul-\'āfiyah.',
    translation: 'Peace be upon you, people of these dwellings, believers and Muslims. We will, if Allah wills, join you. I ask Allah for wellbeing for us and for you.',
    source: 'Sahih Muslim 975',
    link: 'https://sunnah.com/muslim:975',
  ),
  Athkar(
    id: '48',
    duaName: 'Dua for someone who has died',
    textArabic: 'اللَّهُمَّ اغْفِرْ لَهُ وَارْحَمْهُ، وَعَافِهِ وَاعْفُ عَنْهُ',
    transliteration: 'Allāhummaghfir lahu warḥamhu, wa \'āfihi wa\'fu \'anhu.',
    translation: 'O Allah, forgive him and have mercy on him, keep him safe and pardon him.',
    source: 'Sahih Muslim 963',
    link: 'https://sunnah.com/muslim:963',
  ),
  Athkar(
    id: '50',
    duaName: 'Upon hearing good news or blessings',
    textArabic: 'الْحَمْدُ لِلَّهِ الَّذِي بِنِعْمَتِهِ تَتِمُّ الصَّالِحَاتُ',
    transliteration: 'Al-ḥamdu lillāhil-ladhī bini\'matihi tatimmuṣ-ṣāliḥāt.',
    translation:
        'All praise is for Allah, by whose favour good things are completed.',
    source: 'Sunan Ibn Majah 3803',
    link: 'https://sunnah.com/ibnmajah:3803',
  ),
];

class DuaScreen extends StatefulWidget {
  const DuaScreen({super.key, this.initialDuaId});

  /// Opens the screen on this dua (used by the duas list). null = the first dua.
  final String? initialDuaId;

  @override
  State<DuaScreen> createState() => _DuaScreenState();
}

class _DuaScreenState extends State<DuaScreen> {
  late final PageController _pageController;
  String _selectedCategory = 'All';

  final List<String> _categories = ['All', ...duaSections];

  final Map<String, String> _duaCategories = duaCategoryById;

  late final List<Athkar> _duaList = allDuas();

  @override
  void initState() {
    super.initState();
    final start = widget.initialDuaId == null
        ? 0
        : _duaList.indexWhere((d) => d.id == widget.initialDuaId);
    _pageController = PageController(initialPage: start < 0 ? 0 : start);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<Athkar> get _filteredDuas {
    if (_selectedCategory == 'All') {
      return _duaList;
    }
    return _duaList
        .where((dua) => _duaCategories[dua.id] == _selectedCategory)
        .toList();
  }

  void _selectCategory(String category) {
    setState(() {
      _selectedCategory = category;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
  }

  /// Floating round arrow button (same as the zikr screens).
  /// "Source: Sahih Muslim 234", tappable to read it online.
  Widget _sourceChip(Athkar dua) {
    final hasLink = dua.link.isNotEmpty;
    return Material(
      color: AppColors.primaryLight,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: hasLink
            ? () => launchUrl(
                Uri.parse(dua.link),
                mode: LaunchMode.externalApplication,
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  'Source: ${dua.source}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              if (hasLink) ...[
                const SizedBox(width: 6),
                const Icon(
                  Icons.open_in_new,
                  size: 14,
                  color: AppColors.primaryDark,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _arrowButton(_AppIcon icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: _iconWidget(icon, size: 24, color: _teal),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filteredDuas;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Everyday Duas'),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: const TextStyle(
          color: AppColors.textDark,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          fontFamily: 'Inter',
        ),
        leading: IconButton(
          icon: _iconWidget(_backIcon, size: 24, color: AppColors.textDark),
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          IconButton(
            icon: _iconWidget(_fontIcon, size: 24, color: AppColors.textDark),
            tooltip: 'Arabic font',
            onPressed: () => showArabicFontPicker(context),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),

          // Category filter chips
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                return ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) => _selectCategory(category),
                  selectedColor: _teal,
                  backgroundColor: Colors.white,
                  side: BorderSide(color: isSelected ? _teal : Colors.black12),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : _teal,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  showCheckmark: false,
                );
              },
            ),
          ),

          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final dua = filteredList[index];
                final categoryName = _duaCategories[dua.id] ?? 'Daily Routine';
                // index is the position inside the filtered list, so the
                // first/last arrows follow the selected category
                final isFirst = index == 0;
                final isLast = index == filteredList.length - 1;

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        SingleChildScrollView(
                          // extra bottom space so the floating arrows never cover content
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Card with the overlapping number badge
                              Stack(
                                alignment: Alignment.topCenter,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 28),
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.fromLTRB(
                                        20,
                                        50,
                                        20,
                                        40,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(24),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.08,
                                            ),
                                            blurRadius: 15,
                                            offset: const Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: ArabicText(
                                        dua.textArabic,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w600,
                                        color: _textDark,
                                      ),
                                    ),
                                  ),
                                  NurNumberMedallion(
                                    int.tryParse(dua.id) ?? 0,
                                    size: 60,
                                    filled: true,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 24),

                              // Category pill
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _teal.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text(
                                  categoryName,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _teal,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Dua name
                              Text(
                                dua.duaName,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: _textDark,
                                  fontFamily: 'Inter',
                                ),
                              ),

                              const SizedBox(height: 16),

                              // Transliteration
                              Text(
                                dua.transliteration,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: _teal,
                                  height: 1.4,
                                  fontFamily: 'Inter',
                                ),
                              ),

                              const SizedBox(height: 24),

                              // English translation
                              Text(
                                "\"${dua.translation}\"",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF3D4A49),
                                  height: 1.4,
                                  fontFamily: 'Inter',
                                ),
                              ),
                              if (dua.source.isNotEmpty) ...[
                                const SizedBox(height: 18),
                                _sourceChip(dua),
                              ],
                            ],
                          ),
                        ),

                        // Floating arrows: none on the sides that have no page
                        if (!isFirst)
                          Positioned(
                            left: 20,
                            bottom: 20,
                            child: _arrowButton(
                              _prevIcon,
                              () => _pageController.previousPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              ),
                            ),
                          ),
                        if (!isLast)
                          Positioned(
                            right: 20,
                            bottom: 20,
                            child: _arrowButton(
                              _nextIcon,
                              () => _pageController.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
