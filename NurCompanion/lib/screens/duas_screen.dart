import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/athkar_model.dart';
import '../widgets/arabic_text.dart';
import '../widgets/arabic_font_picker.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF336B79);
const Color _cream = Color(0xFFF7F4EB);
const Color _textDark = Color(0xFF1F1F1F);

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

const _AppIcon _backIcon =
    _AppIcon(Icons.arrow_back, svg: 'assets/icons/back.svg');
const _AppIcon _fontIcon =
    _AppIcon(Icons.text_fields, svg: 'assets/icons/font.svg');
const _AppIcon _prevIcon =
    _AppIcon(Icons.arrow_back, svg: 'assets/icons/back.svg');
const _AppIcon _nextIcon =
    _AppIcon(Icons.arrow_forward, svg: 'assets/icons/front.svg');

/// Draws the svg if the icon has one, otherwise the Material fallback.
Widget _iconWidget(_AppIcon icon, {required double size, required Color color}) {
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

  final List<String> _categories = [
    'All',
    'Daily Routine',
    'Masjid & Worship',
    'Food & Drink',
    'Weather & Travel',
    'Health & Protection',
  ];

  //dua ID to its category
  final Map<String, String> _duaCategories = {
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
  };

  late final List<Athkar> _duaList = [
    Athkar(
      id: '1',
      duaName: "Dua during thunder",
      textArabic: '''سُبْـحانَ الّذي يُسَبِّـحُ الـرَّعْدُ بِحَمْـدِهِ وَالملائِكـةُ مِنْ خيـفَته''',
      transliteration: "Subḥāna ‘l-ladhī yusabbiḥur-ra`du bi ḥamdihiwa ‘l-malā'ikatu min khīfatih.",
      translation: 'Glory is to Him Whom thunder and angels glorify due to fear of Him.',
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
      transliteration: "Alhamdulillahil-ladhi at’amana wa saqana, wa ja’alana minal muslimin",
      translation: 'Praise be to Allah who has provided us with food and drink and made us among those who submit to Him.',
    ),
    Athkar(
      id: '5',
      duaName: "When visiting the sick",
      textArabic: 'لَا بَأْسَ طَهُورٌ إِنْ شَاءَ اللَّهُ',
      transliteration: "Lā ba'sa ṭahūrun in shā' Allāh",
      translation: 'Do not worry, it will be a purification (for you), Allah willing',
    ),
    Athkar(
      id: '6',
      duaName: "When entering the toilet",
      textArabic: 'اللَّهُـمَّ إِنِّيْ أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ',
      transliteration: "Allahumma innee A’uzu bika minal-khubuthi wal-khaba-ith",
      translation: 'O Allah, I seek protection in you from the male and female shayateen',
    ),
    Athkar(
      id: '7',
      duaName: "When exiting the toilet",
      textArabic: 'غُفْرَانَكَ الْحَمْدُ لِلَّهِ الَّذِي أَذْهَبَ عَنِّي الْأَذٰى وَعَافَانِي',
      transliteration: "Ghufranaka Alhamdulillah illadhi adhhaba anni al-adha wa ‘aafaanee",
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
      transliteration: "Alḥamdulillāhil-ladhī aḥyānā ba'da mā amātanā wa ilayhin-nushūr.",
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
      translation: 'My Lord, have mercy upon them as they brought me up when I was small.',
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
      transliteration: "Dhahabaẓ-ẓama'u wabtallatil-'urūqu, wa thabatal-ajru in shā' Allāh.",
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
      textArabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّهَا',
      transliteration: "Allāhumma innī as'aluka khayrahā, wa a'ūdhu bika min sharrihā.",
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
  ];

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
        backgroundColor: _teal,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          fontFamily: 'Inter',
        ),
        leading: IconButton(
          icon: _iconWidget(_backIcon, size: 24, color: Colors.white),
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          IconButton(
            icon: _iconWidget(_fontIcon, size: 24, color: Colors.white),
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
                  side: BorderSide(
                    color: isSelected ? _teal : Colors.black12,
                  ),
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
                          padding: const EdgeInsets.fromLTRB(24, 12, 24, 110),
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
                                          20, 50, 20, 40),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(24),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.08),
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
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: const BoxDecoration(
                                      color: _teal,
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      dua.id,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Inter',
                                      ),
                                    ),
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
                                  color: Color(0xFF3A3A3A),
                                  height: 1.4,
                                  fontFamily: 'Inter',
                                ),
                              ),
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