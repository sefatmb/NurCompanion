import 'package:flutter/material.dart';
import '../models/athkar_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/athkar_pager.dart';

class MorningAthkarScreen extends StatefulWidget {
  const MorningAthkarScreen({super.key});

  @override
  State<MorningAthkarScreen> createState() => _MorningAthkarScreenState();
}

class _MorningAthkarScreenState extends State<MorningAthkarScreen> {
  final PageController _pageController = PageController();
  
  late final List<Athkar> _morningAthkarList = [
    Athkar(
      id: '1',
      textArabic: '''أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ''',
      transliteration: "Asbahna wa asbahal-mulku lillah, walhamdu lillah",
      translation: 'We have entered a new day and with it all sovereignty belongs to Allah, praise be to Allah.',
      benefit: 'The Prophet ﷺ said this every morning, recognising that the new day and everything in it belongs to Allah. In its full form he went on to ask for the good of the day and protection from its harm.',
      source: 'Sahih Muslim 2723',
      link: 'https://sunnah.com/muslim:2723a',
      targetCount: 1,
    ),
    Athkar(
      id: '2',
      textArabic: 'سُبْحَانَ اللهِ وَبِحَمْدِهِ',
      transliteration: "Subhanallahi wa bihamdihi",
      translation: 'Glory is to Allah and praise is to Him.',
      benefit: 'Whoever says this 100 times a day has his sins wiped away, even if they are as much as the foam of the sea.',
      source: 'Sahih al-Bukhari 6405, Sahih Muslim 2691',
      link: 'https://sunnah.com/bukhari:6405',
      targetCount: 100,
    ),
    Athkar(
      id: '3',
      textArabic:'''اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ''',
      transliteration: '''Allahu laaa ilaaha illaa huwal haiyul qai-yoom\nlaa taakhuzuhoo sinatunw wa laa nawm\nlahoo maa fissamaawaati wa maa fil ard\nman zallazee yashfaAu indahooo illaa be iznih\nyaAlamu maa baina aideehim wa maa khalfahum\nwa laa yuheetoona beshai immin ilmihee illa be maa shaaaa wasiAa kursiyyuhus samaa waati wal arda \nwa la ya ooduho hifzuhumaa wa huwal aliyyul azeem''',
      translation: """Allah! There is no god ˹worthy of worship˺ except Him, the Ever-Living, All-Sustaining.\nNeither drowsiness nor sleep overtakes Him.\nTo Him belongs whatever is in the heavens and whatever is on the earth.\nWho could possibly intercede with Him without His permission?\nHe ˹fully˺ knows what is ahead of them and what is behind them, but no one can grasp any of His knowledge—except what He wills ˹to reveal˺.\nHis Seat encompasses the heavens and the earth, and the preservation of both does not tire Him.\nFor He is the Most High, the Greatest.""",
      benefit: 'Whoever recites it in the morning is protected from the jinn until evening, and whoever recites it in the evening is protected until morning.',
      source: 'Al-Hakim; authenticated by al-Albani (Hisn al-Muslim 75)',
      link: 'https://sunnah.com/hisn:75',
      targetCount: 1,
    ),
    Athkar(
      id: '4',
      textArabic: '''اَللّٰهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوْتُ وَإِلَيْكَ النُّشُوْرُ''',
      transliteration: "Allahumma bika asbahna, wa bika amsaina, wa bika nahya, wa bika namutu, wa ilayka-n-nushur",
      translation: '''O Allah, by You we have entered the morning and by You we enter upon the evening.\nBy You we live and we die, and to You is the resurrection.''',
      benefit: 'The Prophet ﷺ taught his companions to say this each morning, placing your whole day, your life and your death in Allah\'s hands.',
      source: 'At-Tirmidhi 3391, Abu Dawud 5068',
      link: 'https://sunnah.com/tirmidhi:3391',
      targetCount: 1,
    ),
    Athkar(
      id: '5',
      textArabic: '''رَضِيتُ بِاللَّهِ رَبًّا، وَبِالإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ نَبِيًّا''',
      transliteration: "Radhitu billahi Rabba, wa bil-Islami dina, wa bi-Muhammadin nabiyya",
      translation: 'I am pleased with Allah as my Lord, with Islam as my religion, and with Muhammad (ﷺ) as my Prophet.',
      benefit: 'The Prophet ﷺ said that whoever says this three times in the morning and evening, Allah has promised to make him pleased on the Day of Resurrection.',
      source: 'Abu Dawud 5072; graded weak (da\'if) by al-Albani',
      link: 'https://sunnah.com/abudawud:5072',
      targetCount: 3,
    ),
    Athkar(
      id: '6',
      textArabic: '''يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ''',
      transliteration: "Yaa Hayyu Yaa Qayyoom bi Rahmatika astagheeth\nAslih lee sha’nee kullahu wa laa takilni ilaa nafsi tarfata ‘ayin",
      translation: '''O Ever-Living, O Self-Sustaining, by Your mercy I seek help: set right all my affairs,\nand do not leave me to myself even for the blink of an eye.''',
      benefit: 'The Prophet ﷺ taught this to his daughter Fatimah (ra) to say morning and evening. You ask Allah to put all your affairs right and never leave you to yourself, even for a moment.',
      source: 'Al-Hakim; authenticated by al-Albani (Hisn al-Muslim 88)',
      link: 'https://sunnah.com/hisn:88',
      targetCount: 1,
    ),
    Athkar(
      id: '7',
      textArabic: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      transliteration: 'Bismillahil-ladhi la yadurru ma\'as-mihi shay\'un fil-ardi wa la fis-sama\'i, wa Huwas-Sami\'ul-\'Alim',
      translation: 'In the name of Allah, with whose name nothing on earth or in the heavens can cause harm, and He is the All-Hearing, the All-Knowing.',
      benefit: 'The Prophet ﷺ said: whoever says this three times in the morning, nothing will harm him until evening, and whoever says it three times in the evening, nothing will harm him until morning.',
      source: 'Abu Dawud 5088, at-Tirmidhi 3388; graded sahih by al-Albani',
      link: 'https://sunnah.com/abudawud:5088',
      targetCount: 3,
    ),
    Athkar(
      id: '8',
      textArabic: 'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ. اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفَقْرِ، وَأَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ، لَا إِلَهَ إِلَّا أَنْتَ',
      transliteration: 'Allahumma \'afini fi badani, Allahumma \'afini fi sam\'i, Allahumma \'afini fi basari, la ilaha illa anta.\nAllahumma inni a\'udhu bika minal-kufri wal-faqr, wa a\'udhu bika min \'adhabil-qabr, la ilaha illa anta',
      translation: 'O Allah, grant me health in my body. O Allah, grant me health in my hearing. O Allah, grant me health in my sight. There is no god but You.\nO Allah, I seek refuge in You from disbelief and poverty, and I seek refuge in You from the punishment of the grave. There is no god but You.',
      benefit: 'A dua for good health in your body, hearing and sight, and for protection from poverty and the punishment of the grave. The Prophet ﷺ said it three times every morning and evening.',
      source: 'Abu Dawud 5090; chain graded hasan by al-Albani',
      link: 'https://sunnah.com/abudawud:5090',
      targetCount: 3,
    ),
    Athkar(
      id: '9',
      textArabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا',
      transliteration: 'Allahumma inni as\'aluka \'ilman nafi\'an, wa rizqan tayyiban, wa \'amalan mutaqabbalan',
      translation: 'O Allah, I ask You for beneficial knowledge, good and lawful provision, and deeds that are accepted.',
      benefit: 'A dua for halal provision (rizq) and wealth, useful knowledge and accepted deeds. The Prophet ﷺ said it every morning after the Fajr prayer.',
      source: 'Ibn Majah 925; graded sahih',
      link: 'https://sunnah.com/ibnmajah:925',
      targetCount: 1,
    ),
    Athkar(
      id: '10',
      textArabic: 'سُـبْحانَ الله',
      transliteration: "SubHanallah",
      translation: 'Glory be to Allah',
      benefit: 'Every "SubhanAllah" is written as a charity for you, and it is one of the four phrases most beloved to Allah.',
      source: 'Sahih Muslim 720, 2137',
      link: 'https://sunnah.com/muslim:2137',
      targetCount: 33,
    ),
    Athkar(
      id: '11',
      textArabic: 'ٱلْحَمْدُ لِلَّٰهِ',
      transliteration: "Al-Ḥamdu lillāh",
      translation: 'Praise be to Allah',
      benefit: 'Saying "Alhamdulillah" fills the scale of good deeds on the Day of Judgement.',
      source: 'Sahih Muslim 223',
      link: 'https://sunnah.com/muslim:223',
      targetCount: 33,
    ),
    Athkar(
      id: '12',
      textArabic: 'اللّٰهُ أَكْبَر',
      transliteration: 'Allāhu Akbar',
      translation: 'Allah is the greatest',
      benefit: 'Every "Allahu Akbar" is written as a charity for you, and it is one of the four phrases most beloved to Allah.',
      source: 'Sahih Muslim 720, 2137',
      link: 'https://sunnah.com/muslim:2137',
      targetCount: 34,
    ),
  ];
  
  static const String _dateKey = 'morning_athkar_date';

  String _countKey(String id) => 'morning_athkar_count_$id';

  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _todayString();

    if (prefs.getString(_dateKey) != today) {
      for (final item in _morningAthkarList) {
        await prefs.remove(_countKey(item.id));
      }
      await prefs.setString(_dateKey, today);
      return;
    }

    if (!mounted) return;
    setState(() {
      for (final item in _morningAthkarList) {
        item.currentCount = prefs.getInt(_countKey(item.id)) ?? 0;
      }
    });
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dateKey, _todayString());
    for (final item in _morningAthkarList) {
      await prefs.setInt(_countKey(item.id), item.currentCount);
    }
  }

  void _incrementCounter(int index) {
    setState(() {
      if (_morningAthkarList[index].currentCount < _morningAthkarList[index].targetCount) {
        _morningAthkarList[index].currentCount++;
      }
    });
    _saveProgress();
  }

  void _resetCounters() {
    setState(() {
      for (var item in _morningAthkarList) {
        item.currentCount = 0;
      }
    });
    _saveProgress();
  }

  @override
  Widget build(BuildContext context) {
    return AthkarPager(
      title: 'Morning Zikr',
      athkarList: _morningAthkarList,
      controller: _pageController,
      onIncrement: _incrementCounter,
      onReset: _resetCounters,
    );
  }
}