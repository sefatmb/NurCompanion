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
      benefit: 'The Prophet ﷺ recited this with al-Falaq and an-Nas every night before sleeping, blowing into his palms and wiping over his body, three times. Surah al-Ikhlas is also equal to a third of the Quran.',
      source: 'Sahih al-Bukhari 5017, 5015',
      link: 'https://sunnah.com/bukhari:5017',
      targetCount: 3,
    ),
    Athkar(
      id: '2',
      textArabic: 'بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيْمِ\nقُلْ أَعُوذُ بِرَبِّ ٱلْفَلَقِ ${getAyahMarker(1)} مِن شَرِّ مَا خَلَقَ ${getAyahMarker(2)} وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ ${getAyahMarker(3)} وَمِن شَرِّ ٱلنَّفَّـٰثَـٰتِ فِى ٱلْعُقَدِ ${getAyahMarker(4)} وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ ${getAyahMarker(5)}',
      transliteration: "Bismillaahir Rahmaanir Raheem, Qul AAAoothu birabbil-falaq, Min sharri ma khalaq, Wa min sharri ghaasiqin itha waqab, Wa min sharri an-naffaa-thaati fil-‘uqad, Wa min sharri haasidin itha hasad.",
      translation: '''In the name of Allah, the Most Gracious, the Most Merciful.Say, ˹O Prophet,˺ “I seek refuge in the Lord of the daybreak;From the evil of that which He has created;and from the evil of the night when it grows dark; and from the evil of those ˹witches casting spells by˺ blowing onto knots;and from the evil of an envier when they envy.''',
      benefit: 'Recited with al-Ikhlas and an-Nas before sleeping, as the Prophet ﷺ did every night, for protection from evil, magic and envy.',
      source: 'Sahih al-Bukhari 5017',
      link: 'https://sunnah.com/bukhari:5017',
      targetCount: 3,
    ),
    Athkar(
      id: '3',
      textArabic: 'بِسْمِ اللهِ الرَّحْمٰنِ الرَّحِيْمِ\nقُلْ أَعُوذُ بِرَبِّ ٱلنَّاسِ ${getAyahMarker(1)} مَلِكِ ٱلنَّاسِ ${getAyahMarker(2)} إِلَـٰهِ ٱلنَّاسِ ${getAyahMarker(3)} مِن شَرِّ ٱلْوَسْوَاسِ ٱلْخَنَّاسِ ${getAyahMarker(4)} ٱلَّذِى يُوَسْوِسُ فِى صُدُورِ ٱلنَّاسِ ${getAyahMarker(5)} مِنَ ٱلْجِنَّةِ وَٱلنَّاسِ ${getAyahMarker(6)}',
      transliteration: '''Bismillaahir Rahmaanir Raheem, Qul aAAoothu birabbin-naas, Malikin-naas, Ilaahin-naas, Min sharril-waswaasil-khannaas, Allathee yuwaswisu fee sudoorin-naas, Minal-jinnati wan-naas.''',
      translation: """In the name of Allah, the Most Gracious, the Most Merciful.Say, "I seek refuge in the Lord of mankind,The Sovereign of mankind.The God of mankind,From the evil of the retreating whisperer-Who whispers [evil] into the breasts of mankind-From among the jinn and mankind.""",
      benefit: 'Recited with al-Ikhlas and al-Falaq before sleeping, as the Prophet ﷺ did every night, for protection from the whispers of Shaytan.',
      source: 'Sahih al-Bukhari 5017',
      link: 'https://sunnah.com/bukhari:5017',
      targetCount: 3,
    ),
    Athkar(
      id: '4',
        textArabic:'''اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ''',
      transliteration: '''Allahu laaa ilaaha illaa huwal haiyul qai-yoom\nlaa taakhuzuhoo sinatunw wa laa nawm\nlahoo maa fissamaawaati wa maa fil ard\nman zallazee yashfaAu indahooo illaa be iznih\nyaAlamu maa baina aideehim wa maa khalfahum\nwa laa yuheetoona beshai immin ilmihee illa be maa shaaaa wasiAa kursiyyuhus samaa waati wal arda \nwa la ya ooduho hifzuhumaa wa huwal aliyyul azeem''',
      translation: """Allah! There is no god ˹worthy of worship˺ except Him, the Ever-Living, All-Sustaining.\nNeither drowsiness nor sleep overtakes Him. \nTo Him belongs whatever is in the heavens and whatever is on the earth. \nWho could possibly intercede with Him without His permission? \nHe ˹fully˺ knows what is ahead of them and what is behind them, but no one can grasp any of His knowledge—except what He wills ˹to reveal˺. \nHis Seat encompasses the heavens and the earth, and the preservation of both does not tire Him. \nFor He is the Most High, the Greatest.""",
      benefit: 'Whoever recites it when going to bed has a guardian from Allah watching over him, and no devil will come near him until morning.',
      source: 'Sahih al-Bukhari 2311',
      link: 'https://sunnah.com/bukhari:2311',
      targetCount: 1,
    ),
    Athkar(
      id: '5',
      textArabic: 'ءَامَنَ ٱلرَّسُولُ بِمَآ أُنزِلَ إِلَيْهِ مِن رَّبِّهِۦ وَٱلْمُؤْمِنُونَ ۚ كُلٌّ ءَامَنَ بِٱللَّهِ وَمَلَٰٓئِكَتِهِۦ وَكُتُبِهِۦ وَرُسُلِهِۦ لَا نُفَرِّقُ بَيْنَ أَحَدٍۢ مِّن رُّسُلِهِۦ ۚ وَقَالُوا۟ سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ ٱلْمَصِيرُ ${getAyahMarker(285)} لَا يُكَلِّفُ ٱللَّهُ نَفْسًا إِلَّا وُسْعَهَا ۚ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا ٱكْتَسَبَتْ ۗ رَبَّنَا لَا تُؤَاخِذْنَآ إِن نَّسِينَآ أَوْ أَخْطَأْنَا ۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَآ إِصْرًۭا كَمَا حَمَلْتَهُۥ عَلَى ٱلَّذِينَ مِن قَبْلِنَا ۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهِۦ ۖ وَٱعْفُ عَنَّا وَٱغْفِرْ لَنَا وَٱرْحَمْنَآ ۚ أَنتَ مَوْلَىٰنَا فَٱنصُرْنَا عَلَى ٱلْقَوْمِ ٱلْكَٰفِرِينَ ${getAyahMarker(286)}',
      transliteration: 'Amanar-Rasulu bima unzila ilayhi mir-Rabbihi wal-mu\'minun. Kullun amana billahi wa mala\'ikatihi wa kutubihi wa rusulih, la nufarriqu bayna ahadim-mir-rusulih. Wa qalu sami\'na wa ata\'na, ghufranaka Rabbana wa ilaykal-masir.\nLa yukallifullahu nafsan illa wus\'aha, laha ma kasabat wa \'alayha maktasabat. Rabbana la tu\'akhidhna in nasina aw akhta\'na. Rabbana wa la tahmil \'alayna isran kama hamaltahu \'alal-ladhina min qablina. Rabbana wa la tuhammilna ma la taqata lana bih. Wa\'fu \'anna, waghfir lana, warhamna. Anta mawlana fansurna \'alal-qawmil-kafirin',
      translation: 'The Messenger has believed in what was revealed to him from his Lord, and so have the believers. All of them have believed in Allah and His angels and His books and His messengers, saying, "We make no distinction between any of His messengers." And they say, "We hear and we obey. We seek Your forgiveness, our Lord, and to You is the final destination."\nAllah does not burden a soul beyond what it can bear. It will have the good it has earned, and bear the evil it has earned. "Our Lord, do not blame us if we forget or make a mistake. Our Lord, do not place on us a burden like the one You placed on those before us. Our Lord, do not burden us with what we cannot bear. Pardon us, forgive us and have mercy on us. You are our Protector, so help us against the disbelieving people." (Al-Baqarah 2:285-286)',
      benefit: 'The Prophet ﷺ said: whoever recites the last two verses of Surah al-Baqarah at night, they will be enough for him, protecting him through the night.',
      source: 'Sahih al-Bukhari 5009, Sahih Muslim 807',
      link: 'https://sunnah.com/bukhari:5009',
      targetCount: 1,
    ),
    Athkar(
      id: '6',
      textArabic: '''اللَّهُمَّ بِاسْمِكَ أَمُوتُ وَأَحْيَا''',
      transliteration: "Allahumma bismika amootu wa ahyaa",
      translation: '''O Allah, in Your name I die and I live.''',
      benefit: 'The Prophet ﷺ said this when he lay down to sleep. Sleep is like a small death, so you end your day remembering that your life is in Allah\'s hands.',
      source: 'Sahih al-Bukhari 6324',
      link: 'https://sunnah.com/bukhari:6324',
      targetCount: 1,
    ),
    Athkar(
      id: '7',
      textArabic: 'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ',
      transliteration: 'Bismika Rabbi wada\'tu janbi, wa bika arfa\'uh. Fa in amsakta nafsi farhamha, wa in arsaltaha fahfazha bima tahfazu bihi \'ibadakas-salihin',
      translation: 'In Your name, my Lord, I lay down my side, and by You I raise it. If You take my soul, have mercy on it, and if You send it back, protect it as You protect Your righteous servants.',
      benefit: 'The Prophet ﷺ told us to say this when lying down to sleep. You ask Allah for mercy if your soul is taken during sleep, and for protection if you wake up.',
      source: 'Sahih al-Bukhari 6320, Sahih Muslim 2714',
      link: 'https://sunnah.com/bukhari:6320',
      targetCount: 1,
    ),
    Athkar(
      id: '8',
      textArabic: 'سُـبْحانَ الله',
      transliteration: "SubHanallah",
      translation: 'Glory be to Allah',
      benefit: 'The Prophet ﷺ taught SubhanAllah 33, Alhamdulillah 33 and Allahu Akbar 34 to Ali and Fatimah (ra) for bedtime, and said it is better for them than a servant. Scholars explain that it gives you strength for the next day\'s work.',
      source: 'Sahih al-Bukhari 6318, Sahih Muslim 2727',
      link: 'https://sunnah.com/bukhari:6318',
      targetCount: 33,
    ),
    Athkar(
      id: '9',
      textArabic: 'ٱلْحَمْدُ لِلَّٰهِ',
      transliteration: "Al-Ḥamdu lillāh",
      translation: 'Praise be to Allah',
      benefit: 'The Prophet ﷺ taught SubhanAllah 33, Alhamdulillah 33 and Allahu Akbar 34 to Ali and Fatimah (ra) for bedtime, and said it is better for them than a servant. Scholars explain that it gives you strength for the next day\'s work.',
      source: 'Sahih al-Bukhari 6318, Sahih Muslim 2727',
      link: 'https://sunnah.com/bukhari:6318',
      targetCount: 33,
    ),
    Athkar(
      id: '10',
      textArabic: 'اللّٰهُ أَكْبَر',
      transliteration: 'Allāhu Akbar',
      translation: 'Allah is the greatest',
      benefit: 'The Prophet ﷺ taught SubhanAllah 33, Alhamdulillah 33 and Allahu Akbar 34 to Ali and Fatimah (ra) for bedtime, and said it is better for them than a servant. Scholars explain that it gives you strength for the next day\'s work.',
      source: 'Sahih al-Bukhari 6318, Sahih Muslim 2727',
      link: 'https://sunnah.com/bukhari:6318',
      targetCount: 34,
    ),
    Athkar(
      id: '11',
      textArabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      transliteration: 'Aaoothu bikalimatil-lahit-tammati min sharri ma khalaq.',
      translation: 'I take refuge in Allah’s perfect words from the evil He has created.',
      benefit: 'Saying this in the evening protects you from harm that night. The Prophet ﷺ told a man who had been stung by a scorpion that if he had said it in the evening, it would not have harmed him.',
      source: 'Sahih Muslim 2709',
      link: 'https://sunnah.com/muslim:2709a',
      targetCount: 3,
    ),
    Athkar(
      id: '12',
      textArabic: 'حَسْبِيَ اللَّهُ لَآ إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
      transliteration: 'Hasbiyal-lahu la ilaha illa huwa, AAalayhi tawakkalt, wahuwa rabbul-AAarshil-AAatheem',
      translation: 'Allah is Sufficient for me, none has the right to be worshipped except Him, upon Him I rely and He is Lord of the exalted throne.',
      benefit: 'Abu ad-Darda (ra) said: whoever says this seven times in the morning and evening, Allah will take care of whatever worries him in this world and the next.',
      source: 'Abu Dawud 5081. The words are from the Quran (9:129), but al-Albani grades this hadith fabricated (mawdu\')',
      link: 'https://sunnah.com/abudawud:5081',
      targetCount: 7,
    ),
    Athkar(
      id: '13',
      textArabic: 'اللَّهُمَّ أَسْلَمْتُ نَفْسِي إِلَيْكَ، وَفَوَّضْتُ أَمْرِي إِلَيْكَ، وَوَجَّهْتُ وَجْهِي إِلَيْكَ، وَأَلْجَأْتُ ظَهْرِي إِلَيْكَ، رَغْبَةً وَرَهْبَةً إِلَيْكَ، لَا مَلْجَأَ وَلَا مَنْجَا مِنْكَ إِلَّا إِلَيْكَ، آمَنْتُ بِكِتَابِكَ الَّذِي أَنْزَلْتَ، وَبِنَبِيِّكَ الَّذِي أَرْسَلْتَ',
      transliteration: 'Allahumma aslamtu nafsi ilayk, wa fawwadtu amri ilayk, wa wajjahtu wajhi ilayk, wa alja\'tu zahri ilayk, raghbatan wa rahbatan ilayk. La malja\'a wa la manja minka illa ilayk. Amantu bikitabikal-ladhi anzalt, wa binabiyyikal-ladhi arsalt',
      translation: 'O Allah, I submit myself to You, I entrust my affairs to You, I turn my face to You, and I rely completely on You, out of hope in You and fear of You. There is no refuge and no escape from You except to You. I believe in Your Book which You revealed and in Your Prophet whom You sent.',
      benefit: 'The Prophet ﷺ said to make this the last thing you say before sleeping. If you die that night, you die upon the natural faith (fitrah).',
      source: 'Sahih al-Bukhari 247, Sahih Muslim 2710',
      link: 'https://sunnah.com/bukhari:247',
      targetCount: 1,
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