import 'package:flutter/material.dart';
import '../models/athkar_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/athkar_pager.dart';

class EveningAthkarScreen extends StatefulWidget {
  const EveningAthkarScreen({super.key});

  @override
  State<EveningAthkarScreen> createState() => _EveningAthkarScreenState();
}

class _EveningAthkarScreenState extends State<EveningAthkarScreen> {
  final PageController _pageController = PageController();

  late final List<Athkar> _eveningAthkarList = [
    Athkar(
      id: '1',
      textArabic: '''أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ''',
      transliteration: "Amsayna wa amsal-mulku lillah, walhamdu lillah",
      translation: 'We have entered the evening and with it all sovereignty belongs to Allah, praise be to Allah.',
      targetCount: 1,
    ),
    Athkar(
      id: '2',
      textArabic: '''اَللّٰهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوْتُ وَإِلَيْكَ الْمَصِيْرُ''',
      transliteration: "Allahumma bika amsayna, wa bika asbahna, wa bika nahya, wa bika namutu, wa ilaykal-maseer",
      translation: '''O Allah, by You we have entered the evening and by You we enter upon the morning. \nBy You we live and we die, and to You is the return.''',
      targetCount: 1,
    ),
    Athkar(
      id: '3',
      textArabic:'''اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ''',
      transliteration: '''Allahu laaa ilaaha illaa huwal haiyul qai-yoom\nlaa taakhuzuhoo sinatunw wa laa nawm\nlahoo maa fissamaawaati wa maa fil ard\nman zallazee yashfaAu indahooo illaa be iznih\nyaAlamu maa baina aideehim wa maa khalfahum\nwa laa yuheetoona beshai immin ilmihee illa be maa shaaaa wasiAa kursiyyuhus samaa waati wal arda \nwa la ya ooduho hifzuhumaa wa huwal aliyyul azeem''',
      translation: """Allah! There is no god ˹worthy of worship˺ except Him, the Ever-Living, All-Sustaining.\nNeither drowsiness nor sleep overtakes Him. \nTo Him belongs whatever is in the heavens and whatever is on the earth. \nWho could possibly intercede with Him without His permission? \nHe ˹fully˺ knows what is ahead of them and what is behind them, but no one can grasp any of His knowledge—except what He wills ˹to reveal˺. \nHis Seat encompasses the heavens and the earth, and the preservation of both does not tire Him. \nFor He is the Most High, the Greatest.""",
      targetCount: 1,
    ),
    Athkar(
      id: '4',
      textArabic: '''رَضِيتُ بِاللَّهِ رَبًّا، وَبِالإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ نَبِيًّا''',
      transliteration: "Radhitu billahi Rabba, wa bil-Islami dina, wa bi-Muhammadin nabiyya",
      translation: 'I am pleased with Allah as my Lord, with Islam as my religion, and with Muhammad (ﷺ) as my Prophet.',
      targetCount: 3,
    ),
    Athkar(
      id: '5',
      textArabic: '''يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ''',
      transliteration: "Yaa Hayyu Yaa Qayyoom bi Rahmatika astagheeth\nAslih lee sha’nee kullahu wa laa takilni ilaa nafsi tarfata ‘ayin",
      translation: '''O Ever Living One, O Self-Sustaining One, by You Mercy do I ask for your support in setting all my affairs right.\nDo not leave me to my soul for so much as a the blink of an eye.''',
      targetCount: 1,
    ), 
    Athkar(
      id: '6',
      textArabic: 'سُـبْحانَ الله',
      transliteration: "SubHanallah",
      translation: 'Glory be to Allah',
      targetCount: 33,
    ),    
    Athkar(
      id: '7',
      textArabic: 'ٱلْحَمْدُ لِلَّٰهِ',
      transliteration: "Al-Ḥamdu lillāh",
      translation: 'Praise be to Allah',
      targetCount: 33,
    ), 
    Athkar(
      id: '8',
      textArabic: 'اللّٰهُ أَكْبَر',
      transliteration: 'Allāhu Akbar',
      translation: 'Allah is the greatest',
      targetCount: 34,
    ), 
    Athkar(
      id: '9',
      textArabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      transliteration: 'Aaoothu bikalimatil-lahit-tammati min sharri ma khalaq.',
      translation: 'I take refuge in Allah’s perfect words from the evil He has created.',
      targetCount: 3,
    ), 
    Athkar(
      id: '10',
      textArabic: 'حَسْبِيَ اللَّهُ لَآ إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
      transliteration: 'Hasbiyal-lahu la ilaha illa huwa, AAalayhi tawakkalt, wahuwa rabbul-AAarshil-AAatheem',
      translation: 'Allah is Sufficient for me, none has the right to be worshipped except Him, upon Him I rely and He is Lord of the exalted throne.',
      targetCount: 7,
    ), 
  ];
  
  static const String _dateKey = 'evening_athkar_date';

  String _countKey(String id) => 'evening_athkar_count_$id';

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

    // New day: clear yesterday's counts and start fresh
    if (prefs.getString(_dateKey) != today) {
      for (final item in _eveningAthkarList) {
        await prefs.remove(_countKey(item.id));
      }
      await prefs.setString(_dateKey, today);
      return;
    }

    // Same day: restore saved counts
    if (!mounted) return;
    setState(() {
      for (final item in _eveningAthkarList) {
        item.currentCount = prefs.getInt(_countKey(item.id)) ?? 0;
      }
    });
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dateKey, _todayString());
    for (final item in _eveningAthkarList) {
      await prefs.setInt(_countKey(item.id), item.currentCount);
    }
  }
  
  void _incrementCounter(int index) {
    setState(() {
      if (_eveningAthkarList[index].currentCount < _eveningAthkarList[index].targetCount) {
        _eveningAthkarList[index].currentCount++;
      }
    });
    _saveProgress();
  }

  void _resetCounters() {
    setState(() {
      for (var item in _eveningAthkarList) {
        item.currentCount = 0;
      }
    });
    _saveProgress();
  }

  @override
  Widget build(BuildContext context) {
    return AthkarPager(
      title: 'Evening Zikr',
      athkarList: _eveningAthkarList,
      controller: _pageController,
      onIncrement: _incrementCounter,
      onReset: _resetCounters,
    );
  }
}