import 'package:flutter/material.dart';
import '../models/athkar_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/athkar_pager.dart';

class SleepAthkarScreen extends StatefulWidget {
  const SleepAthkarScreen({super.key});

  @override
  State<SleepAthkarScreen> createState() => _SleepAthkarScreenState();
}

class _SleepAthkarScreenState extends State<SleepAthkarScreen> {
  final PageController _pageController = PageController();

  String getAyahMarker(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    
    String arabicNumber = number
        .toString()
        .split('')
        .map((digit) => arabicDigits[int.parse(digit)])
        .join();
        
    return '\u06DD$arabicNumber';
  }
  
  late final List<Athkar> _sleepAthkarList = [
    Athkar(
      id: '1',
      textArabic: 'بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيْمِ\nقُلْ هُوَ ٱللَّهُ أَحَدٌ ${getAyahMarker(1)} ٱللَّهُ ٱلصَّمَدُ ${getAyahMarker(2)} لَمْ يَلِدْ وَلَمْ يُولَدْ ${getAyahMarker(3)} وَلَمْ يَكُن لَّهُۥ كُفُوًا أَحَدٌ ${getAyahMarker(4)}',
      transliteration: "Bismillaahir Rahmaanir Raheem,Qul Huwallahu Ahad, Allahus-Samad,Lam yalid wa lam yoolad,Wa lam yakun lahu kufuwan ahad.",
      translation: 'In the name of Allah, the Most Gracious, the Most Merciful. Say: He is Allah, the One and Only; Allah, the Eternal, Absolute; He begetteth not, nor is He begotten; And there is none like unto Him.',
      targetCount: 3,
    ),
    Athkar(
      id: '2',
      textArabic: 'بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيْمِ\nقُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ ${getAyahMarker(1)} مِن شَرِّ مَا خَلَقَ ${getAyahMarker(2)} وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ ${getAyahMarker(3)} وَمِن شَرِّ ٱلنَّفَّـٰثَـٰتِ فِى ٱلْعُقَدِ ${getAyahMarker(4)} وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ ${getAyahMarker(5)}',
      transliteration: "Bismillaahir Rahmaanir Raheem, Qul AAAoothu birabbil-falaq, Min sharri ma khalaq, Wa min sharri ghaasiqin itha waqab, Wa min sharri an-naffaa-thaati fil-‘uqad, Wa min sharri haasidin itha hasad.",
      translation: '''In the name of Allah, the Most Gracious, the Most Merciful.Say, ˹O Prophet,˺ “I seek refuge in the Lord of the daybreak;From the evil of that which He has created;and from the evil of the night when it grows dark; and from the evil of those ˹witches casting spells by˺ blowing onto knots;and from the evil of an envier when they envy.''',
      targetCount: 3,
    ),
    Athkar(
      id: '3',
      textArabic: 'بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيْمِ\nقُلْ أَعُوذُ بِرَبِّ ٱلنَّاسِ ${getAyahMarker(1)} مَلِكِ ٱلنَّاسِ ${getAyahMarker(2)} إِلَـٰهِ ٱلنَّاسِ ${getAyahMarker(3)} مِن شَرِّ ٱلْوَسْوَاسِ ٱلْخَنَّاسِ ${getAyahMarker(4)} ٱلَّذِى يُوَسْوِسُ فِى صُدُورِ ٱلنَّاسِ ${getAyahMarker(5)} مِنَ ٱلْجِنَّةِ وَٱلنَّاسِ ${getAyahMarker(6)}',
      transliteration: '''Bismillaahir Rahmaanir Raheem, Qul aAAoothu birabbin-naas, Malikin-naas, Ilaahin-naas, Min sharril-waswaasil-khannaas, Allathee yuwaswisu fee sudoorin-naas, Minal-jinnati wan-naas.''',
      translation: """In the name of Allah, the Most Gracious, the Most Merciful.Say, "I seek refuge in the Lord of mankind,The Sovereign of mankind.The God of mankind,From the evil of the retreating whisperer-Who whispers [evil] into the breasts of mankind-From among the jinn and mankind.""",
      targetCount: 3,
    ),
    Athkar(
      id: '4',
        textArabic:'''اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ''',
      transliteration: '''Allahu laaa ilaaha illaa huwal haiyul qai-yoom\nlaa taakhuzuhoo sinatunw wa laa nawm\nlahoo maa fissamaawaati wa maa fil ard\nman zallazee yashfaAu indahooo illaa be iznih\nyaAlamu maa baina aideehim wa maa khalfahum\nwa laa yuheetoona beshai immin ilmihee illa be maa shaaaa wasiAa kursiyyuhus samaa waati wal arda \nwa la ya ooduho hifzuhumaa wa huwal aliyyul azeem''',
      translation: """Allah! There is no god ˹worthy of worship˺ except Him, the Ever-Living, All-Sustaining.\nNeither drowsiness nor sleep overtakes Him. \nTo Him belongs whatever is in the heavens and whatever is on the earth. \nWho could possibly intercede with Him without His permission? \nHe ˹fully˺ knows what is ahead of them and what is behind them, but no one can grasp any of His knowledge—except what He wills ˹to reveal˺. \nHis Seat encompasses the heavens and the earth, and the preservation of both does not tire Him. \nFor He is the Most High, the Greatest.""",
      targetCount: 1,
    ),
    Athkar(
      id: '5',
      textArabic: '''اللَّهُمَّ بِاسْمِكَ أَمُوتُ وَأَحْيَا''',
      transliteration: "Allahumma bismika amootu wa ahyaa",
      translation: '''O Allah, in Your name I die and I live.''',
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
  
  static const String _dateKey = 'sleep_athkar_date';

  String _countKey(String id) => 'sleep_athkar_count_$id';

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
      for (final item in _sleepAthkarList) {
        await prefs.remove(_countKey(item.id));
      }
      await prefs.setString(_dateKey, today);
      return;
    }

    if (!mounted) return;
    setState(() {
      for (final item in _sleepAthkarList) {
        item.currentCount = prefs.getInt(_countKey(item.id)) ?? 0;
      }
    });
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dateKey, _todayString());
    for (final item in _sleepAthkarList) {
      await prefs.setInt(_countKey(item.id), item.currentCount);
    }
  }
  
  void _incrementCounter(int index) {
    setState(() {
      if (_sleepAthkarList[index].currentCount < _sleepAthkarList[index].targetCount) {
        _sleepAthkarList[index].currentCount++;
      }
    });
    _saveProgress();
  }

  void _resetCounters() {
    setState(() {
      for (var item in _sleepAthkarList) {
        item.currentCount = 0;
      }
    });
    _saveProgress();
  }

  @override
  Widget build(BuildContext context) {
    return AthkarPager(
      title: 'Sleep Zikr',
      athkarList: _sleepAthkarList,
      controller: _pageController,
      onIncrement: _incrementCounter,
      onReset: _resetCounters,
    );
  }
}