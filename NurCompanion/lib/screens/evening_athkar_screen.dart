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
      benefit: 'The Prophet ﷺ said this every evening, recognising that the night and everything in it belongs to Allah. In its full form he went on to ask for the good of the night and protection from its harm.',
      source: 'Sahih Muslim 2723',
      link: 'https://sunnah.com/muslim:2723a',
      targetCount: 1,
    ),
    Athkar(
      id: '2',
      textArabic: '''اَللّٰهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوْتُ وَإِلَيْكَ الْمَصِيْرُ''',
      transliteration: "Allahumma bika amsayna, wa bika asbahna, wa bika nahya, wa bika namutu, wa ilaykal-maseer",
      translation: '''O Allah, by You we have entered the evening and by You we enter upon the morning. \nBy You we live and we die, and to You is the return.''',
      benefit: 'The Prophet ﷺ taught his companions to say this each evening, placing your night, your life and your death in Allah\'s hands.',
      source: 'At-Tirmidhi 3391, Abu Dawud 5068',
      link: 'https://sunnah.com/tirmidhi:3391',
      targetCount: 1,
    ),
    Athkar(
      id: '3',
      textArabic:'''اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ''',
      transliteration: '''Allahu laaa ilaaha illaa huwal haiyul qai-yoom\nlaa taakhuzuhoo sinatunw wa laa nawm\nlahoo maa fissamaawaati wa maa fil ard\nman zallazee yashfaAu indahooo illaa be iznih\nyaAlamu maa baina aideehim wa maa khalfahum\nwa laa yuheetoona beshai immin ilmihee illa be maa shaaaa wasiAa kursiyyuhus samaa waati wal arda \nwa la ya ooduho hifzuhumaa wa huwal aliyyul azeem''',
      translation: """Allah! There is no god ˹worthy of worship˺ except Him, the Ever-Living, All-Sustaining.\nNeither drowsiness nor sleep overtakes Him. \nTo Him belongs whatever is in the heavens and whatever is on the earth. \nWho could possibly intercede with Him without His permission? \nHe ˹fully˺ knows what is ahead of them and what is behind them, but no one can grasp any of His knowledge—except what He wills ˹to reveal˺. \nHis Seat encompasses the heavens and the earth, and the preservation of both does not tire Him. \nFor He is the Most High, the Greatest.""",
      benefit: 'Whoever recites it in the morning is protected from the jinn until evening, and whoever recites it in the evening is protected until morning.',
      source: 'Al-Hakim; authenticated by al-Albani (Hisn al-Muslim 75)',
      link: 'https://sunnah.com/hisn:75',
      targetCount: 1,
    ),
    Athkar(
      id: '4',
      textArabic: '''رَضِيتُ بِاللَّهِ رَبًّا، وَبِالإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ نَبِيًّا''',
      transliteration: "Radhitu billahi Rabba, wa bil-Islami dina, wa bi-Muhammadin nabiyya",
      translation: 'I am pleased with Allah as my Lord, with Islam as my religion, and with Muhammad (ﷺ) as my Prophet.',
      benefit: 'The Prophet ﷺ said that whoever says this three times in the morning and evening, Allah has promised to make him pleased on the Day of Resurrection.',
      source: 'Abu Dawud 5072; graded weak (da\'if) by al-Albani',
      link: 'https://sunnah.com/abudawud:5072',
      targetCount: 3,
    ),
    Athkar(
      id: '5',
      textArabic: '''يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ''',
      transliteration: "Yaa Hayyu Yaa Qayyoom bi Rahmatika astagheeth\nAslih lee sha’nee kullahu wa laa takilni ilaa nafsi tarfata ‘ayin",
      translation: '''O Ever-Living, O Self-Sustaining, by Your mercy I seek help: set right all my affairs,\nand do not leave me to myself even for the blink of an eye.''',
      benefit: 'The Prophet ﷺ taught this to his daughter Fatimah (ra) to say morning and evening. You ask Allah to put all your affairs right and never leave you to yourself, even for a moment.',
      source: 'Al-Hakim; authenticated by al-Albani (Hisn al-Muslim 88)',
      link: 'https://sunnah.com/hisn:88',
      targetCount: 1,
    ),
    Athkar(
      id: '6',
      textArabic: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ لَكَ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
      transliteration: 'Allahumma anta Rabbi la ilaha illa anta, khalaqtani wa ana \'abduka, wa ana \'ala \'ahdika wa wa\'dika mastata\'tu, a\'udhu bika min sharri ma sana\'tu, abu\'u laka bini\'matika \'alayya, wa abu\'u laka bidhanbi faghfir li, fa innahu la yaghfirudh-dhunuba illa anta',
      translation: 'O Allah, You are my Lord, there is no god but You. You created me and I am Your servant, and I keep Your covenant and promise as best I can. I seek refuge in You from the evil I have done. I acknowledge Your blessings upon me and I acknowledge my sins, so forgive me, for none forgives sins except You.',
      benefit: 'The Prophet ﷺ called this the best way to ask for forgiveness. Whoever says it in the evening with firm faith and dies before morning will be among the people of Paradise, and the same for the morning.',
      source: 'Sahih al-Bukhari 6306',
      link: 'https://sunnah.com/bukhari:6306',
      targetCount: 1,
    ),
    Athkar(
      id: '7',
      textArabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي، وَآمِنْ رَوْعَاتِي، اللَّهُمَّ احْفَظْنِي مِنْ بَيْنِ يَدَيَّ، وَمِنْ خَلْفِي، وَعَنْ يَمِينِي، وَعَنْ شِمَالِي، وَمِنْ فَوْقِي، وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي',
      transliteration: 'Allahumma inni as\'alukal-\'afiyata fid-dunya wal-akhirah. Allahumma inni as\'alukal-\'afwa wal-\'afiyata fi dini wa dunyaya wa ahli wa mali. Allahummastur \'awrati, wa amin raw\'ati. Allahummahfazni min bayni yadayya, wa min khalfi, wa \'an yamini, wa \'an shimali, wa min fawqi, wa a\'udhu bi\'azamatika an ughtala min tahti',
      translation: 'O Allah, I ask You for well-being in this world and the Hereafter. O Allah, I ask You for pardon and well-being in my religion, my worldly life, my family and my wealth. O Allah, cover my faults and calm my fears. O Allah, protect me from in front of me and behind me, from my right and my left, and from above me, and I seek refuge in Your greatness from being struck down from beneath me.',
      benefit: 'The Prophet ﷺ never missed this dua morning or evening. It asks Allah for health and well-being in this life and the next, and protection for your faith, your family and your wealth from every direction.',
      source: 'Abu Dawud 5074, Ibn Majah 3871; graded sahih by al-Albani',
      link: 'https://sunnah.com/abudawud:5074',
      targetCount: 1,
    ),
    Athkar(
      id: '8',
      textArabic: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      transliteration: 'Bismillahil-ladhi la yadurru ma\'as-mihi shay\'un fil-ardi wa la fis-sama\'i, wa Huwas-Sami\'ul-\'Alim',
      translation: 'In the name of Allah, with whose name nothing on earth or in the heavens can cause harm, and He is the All-Hearing, the All-Knowing.',
      benefit: 'The Prophet ﷺ said: whoever says this three times in the morning, nothing will harm him until evening, and whoever says it three times in the evening, nothing will harm him until morning.',
      source: 'Abu Dawud 5088, at-Tirmidhi 3388; graded sahih by al-Albani',
      link: 'https://sunnah.com/abudawud:5088',
      targetCount: 3,
    ),
    Athkar(
      id: '9',
      textArabic: 'سُـبْحانَ الله',
      transliteration: "SubHanallah",
      translation: 'Glory be to Allah',
      benefit: 'Every "SubhanAllah" is written as a charity for you, and it is one of the four phrases most beloved to Allah.',
      source: 'Sahih Muslim 720, 2137',
      link: 'https://sunnah.com/muslim:2137',
      targetCount: 33,
    ),
    Athkar(
      id: '10',
      textArabic: 'ٱلْحَمْدُ لِلَّٰهِ',
      transliteration: "Al-Ḥamdu lillāh",
      translation: 'Praise be to Allah',
      benefit: 'Saying "Alhamdulillah" fills the scale of good deeds on the Day of Judgement.',
      source: 'Sahih Muslim 223',
      link: 'https://sunnah.com/muslim:223',
      targetCount: 33,
    ),
    Athkar(
      id: '11',
      textArabic: 'اللّٰهُ أَكْبَر',
      transliteration: 'Allāhu Akbar',
      translation: 'Allah is the greatest',
      benefit: 'Every "Allahu Akbar" is written as a charity for you, and it is one of the four phrases most beloved to Allah.',
      source: 'Sahih Muslim 720, 2137',
      link: 'https://sunnah.com/muslim:2137',
      targetCount: 34,
    ),
    Athkar(
      id: '12',
      textArabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      transliteration: 'Aaoothu bikalimatil-lahit-tammati min sharri ma khalaq.',
      translation: 'I take refuge in Allah’s perfect words from the evil He has created.',
      benefit: 'Saying this in the evening protects you from harm that night. The Prophet ﷺ told a man who had been stung by a scorpion that if he had said it in the evening, it would not have harmed him.',
      source: 'Sahih Muslim 2709',
      link: 'https://sunnah.com/muslim:2709a',
      targetCount: 3,
    ),
    Athkar(
      id: '13',
      textArabic: 'حَسْبِيَ اللَّهُ لَآ إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
      transliteration: 'Hasbiyal-lahu la ilaha illa huwa, AAalayhi tawakkalt, wahuwa rabbul-AAarshil-AAatheem',
      translation: 'Allah is Sufficient for me, none has the right to be worshipped except Him, upon Him I rely and He is Lord of the exalted throne.',
      benefit: 'Abu ad-Darda (ra) said: whoever says this seven times in the morning and evening, Allah will take care of whatever worries him in this world and the next.',
      source: 'Abu Dawud 5081. The words are from the Quran (9:129), but al-Albani grades this hadith fabricated (mawdu\')',
      link: 'https://sunnah.com/abudawud:5081',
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