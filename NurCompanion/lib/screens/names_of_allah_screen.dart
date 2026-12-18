import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../widgets/arabic_text.dart';
import '../widgets/arabic_font_picker.dart';
import 'collection_guide_screen.dart'
    show GuideReference, guideReferenceChip, collectionsGuidelineFooter;

// Same palette as the other screens
const Color _teal = Color(0xFF336B79);
const Color _cream = Color(0xFFF7F4EB);
const Color _brown = Color(0xFFA57D5C);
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
const _AppIcon _infoIcon = _AppIcon(Icons.info_outline, svg: 'assets/icons/info.svg');
const _AppIcon _searchIcon = _AppIcon(Icons.search, svg: 'assets/icons/search.svg');
const _AppIcon _chevronIcon =
    _AppIcon(Icons.chevron_right, svg: 'assets/icons/front.svg');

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

class AllahName {
  final int number;
  final String arabic;
  final String transliteration;
  final String meaning;
  final String description;

  const AllahName({
    required this.number,
    required this.arabic,
    required this.transliteration,
    required this.meaning,
    required this.description,
  });
}

class NamesOfAllahScreen extends StatefulWidget {
  const NamesOfAllahScreen({super.key, this.initialNumber});

  /// Open the details of this name (1-99) straight away, e.g. from Discover.
  final int? initialNumber;

  @override
  State<NamesOfAllahScreen> createState() => _NamesOfAllahScreenState();
}

class _NamesOfAllahScreenState extends State<NamesOfAllahScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final n = widget.initialNumber;
    if (n != null && n >= 1 && n <= _allNames.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showNameDetailsBottomSheet(context, _allNames[n - 1]);
      });
    }
  }

  static const List<AllahName> _allNames = allahNames;


  // Arabic diacritics (harakat), tatweel and the hamza seat on alif, so a
  // search for "الرحمن" also finds "الرَّحْمَنُ".
  static final RegExp _harakat = RegExp('[\u064B-\u065F\u0670\u0640]');
  static String _plainArabic(String s) => s
      .replaceAll(_harakat, '')
      .replaceAll(RegExp('[\u0622\u0623\u0625]'), '\u0627');

  List<AllahName> get _filteredNames {
    if (_searchQuery.trim().isEmpty) return _allNames;
    final query = _searchQuery.trim().toLowerCase();
    final arabicQuery = _plainArabic(_searchQuery.trim());
    return _allNames.where((item) {
      return item.number.toString() == query ||
          item.transliteration.toLowerCase().contains(query) ||
          item.transliteration.toLowerCase().replaceAll(' ', '-').contains(query) ||
          item.meaning.toLowerCase().contains(query) ||
          _plainArabic(item.arabic).contains(arabicQuery);
    }).toList();
  }

  void _showNameDetailsBottomSheet(BuildContext context, AllahName item) {
    var index = item.number - 1; // position in _allNames
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: 600),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final name = _allNames[index];
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // "12 of 99"
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: _cream,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${name.number} of 99',
                          style: const TextStyle(
                            color: _brown,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Arabic name
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: ArabicText(
                        name.arabic,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: _textDark,
                      ),
                    ),

                    // Transliteration
                    Text(
                      name.transliteration,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _teal,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Meaning
                    Text(
                      name.meaning,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _textDark,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Inter',
                      ),
                    ),
                    const Divider(color: Colors.black12, height: 28),

                    // Description
                    Text(
                      name.description,
                      style: const TextStyle(
                        color: Color(0xFF3A3A3A),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.45,
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Previous / next name
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: _sheetButtonStyle,
                            onPressed: index == 0
                                ? null
                                : () => setSheetState(() => index--),
                            icon: const Icon(Icons.arrow_back, size: 18),
                            label: const Text('Previous'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: _sheetButtonStyle,
                            onPressed: index == _allNames.length - 1
                                ? null
                                : () => setSheetState(() => index++),
                            icon: const Icon(Icons.arrow_forward, size: 18),
                            label: const Text('Next'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static final ButtonStyle _sheetButtonStyle = OutlinedButton.styleFrom(
    foregroundColor: _teal,
    side: const BorderSide(color: _teal, width: 1.5),
    padding: const EdgeInsets.symmetric(vertical: 12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    textStyle: const TextStyle(
      fontWeight: FontWeight.w600,
      fontFamily: 'Inter',
    ),
  );

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '99 Names of Allah',
          style: TextStyle(
            color: _teal,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Prophet Muhammad (ﷺ) said:\n\n"Allah has ninety-nine names, one hundred less one; and he who memorizes them all by heart will enter Paradise."\n\nTap any name to read its meaning and explanation, then use Previous and Next to go through them in order.\n\nThe list follows the well-known order narrated by at-Tirmidhi. Scholars note that this listing of the names is a weaker narration than the hadith above.',
                style: TextStyle(
                  color: Color(0xFF3A3A3A),
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  guideReferenceChip(
                    context,
                    const GuideReference(
                        'Sahih al-Bukhari 7392', 'https://sunnah.com/bukhari:7392'),
                  ),
                  guideReferenceChip(
                    context,
                    const GuideReference(
                        'At-Tirmidhi 3507', 'https://sunnah.com/tirmidhi:3507'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              collectionsGuidelineFooter(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(
                color: _teal,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final names = _filteredNames;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Names of Allah'),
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
          IconButton(
            icon: _iconWidget(_infoIcon, size: 24, color: Colors.white),
            tooltip: 'About',
            onPressed: () => _showInfoDialog(context),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Column(
            children: [
              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: TextField(
                    cursorColor: _teal,
                    style: const TextStyle(
                      color: _textDark,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Search by name, number, or meaning...',
                      hintStyle: const TextStyle(
                        color: Colors.black38,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Inter',
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(12),
                        child: _iconWidget(_searchIcon, size: 22, color: _brown),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),

              // List of 99 Names
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: names.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = names[index];
                    return Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      elevation: 0,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => _showNameDetailsBottomSheet(context, item),
                        child: Ink(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // Number badge
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: _teal,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${item.number}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    fontFamily: 'Inter',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Arabic name
                              Expanded(
                                flex: 5,
                                child: ArabicText(
                                  item.arabic,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                  color: _textDark,
                                ),
                              ),

                              // Transliteration + meaning
                              Expanded(
                                flex: 5,
                                child: Column(
                                  children: [
                                    Text(
                                      item.transliteration,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: _teal,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'Inter',
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.meaning,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Color(0xFF6B6B6B),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        height: 1.3,
                                        fontFamily: 'Inter',
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Arrow
                              _iconWidget(_chevronIcon, size: 22, color: _brown),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 99 Names, in the order narrated by at-Tirmidhi. Also used by Discover.
const List<AllahName> allahNames = [
  AllahName(number: 1, arabic: 'الرَّحْمَنُ', transliteration: 'Ar Rahmaan', meaning: 'The Most Gracious', description: 'He who wills goodness and mercy for all His creatures in this world and the Hereafter.'),
  AllahName(number: 2, arabic: 'الرَّحِيمُ', transliteration: 'Ar Raheem', meaning: 'The Merciful', description: 'He who acts with extreme kindness and bestows special mercy upon the believers.'),
  AllahName(number: 3, arabic: 'الْمَلِكُ', transliteration: 'Al Malik', meaning: 'The King / Eternal Lord', description: 'The Sovereign Lord, The One with the complete Dominion, the One Whose Dominion is clear from imperfection.'),
  AllahName(number: 4, arabic: 'الْقُدُّوسُ', transliteration: 'Al Quddus', meaning: 'The Purest', description: 'The One who is pure from any imperfection and clear from children and adversaries.'),
  AllahName(number: 5, arabic: 'السَّلَامُ', transliteration: 'As Salaam', meaning: 'The Source of Peace', description: 'The one who provides peace, calm and serenity. By citing this name, we declare peace for ourselves and for those around us.'),
  AllahName(number: 6, arabic: 'الْمُؤْمِنُ', transliteration: "Al Mu'min", meaning: 'The Inspirer of Faith', description: 'The One who witnessed for Himself that no one is God but Him, and who grants security and faith to His servants.'),
  AllahName(number: 7, arabic: 'الْمُهَيْمِنُ', transliteration: 'Al Muhaymin', meaning: 'The Guardian', description: 'The One who witnesses the saying and deeds of His creatures and watches over all things.'),
  AllahName(number: 8, arabic: 'الْعَزِيزُ', transliteration: 'Al Azeez', meaning: 'The Mighty / All-Powerful', description: 'The Strong, The Defeater who is never defeated and whose might overcomes all.'),
  AllahName(number: 9, arabic: 'الْجَبَّارُ', transliteration: 'Al Jabbaar', meaning: 'The Compeller / Restorer', description: 'The One that nothing happens in His Dominion except that which He willed, and who mends the brokenhearted.'),
  AllahName(number: 10, arabic: 'الْمُتَكَبِّرُ', transliteration: 'Al Mutakabbir', meaning: 'The Supreme / Majestic', description: 'The One who is clear from the attributes of the creatures and from resembling them in greatness.'),
  AllahName(number: 11, arabic: 'الْخَالِقُ', transliteration: 'Al Khaaliq', meaning: 'The Creator', description: 'The One who brings everything from non-existence to existence.'),
  AllahName(number: 12, arabic: 'الْبَارِئُ', transliteration: 'Al Baari', meaning: 'The Maker of Order', description: 'The Creator who has the Power to turn the entities into distinct forms free from any flaw.'),
  AllahName(number: 13, arabic: 'الْمُصَوِّرُ', transliteration: 'Al Musawwir', meaning: 'The Shaper of Beauty', description: 'The One who forms His creatures in different pictures and unique shapes.'),
  AllahName(number: 14, arabic: 'الْغَفَّارُ', transliteration: 'Al Ghaffaar', meaning: 'The Forgiving', description: 'The One who forgives the sins of His slaves time and time again.'),
  AllahName(number: 15, arabic: 'الْقَهَّارُ', transliteration: 'Al Qahhaar', meaning: 'The Subduer', description: 'The Dominant, The One who has the perfect Power and is not unable over anything.'),
  AllahName(number: 16, arabic: 'الْوَهَّابُ', transliteration: 'Al Wahhaab', meaning: 'The Giver of All', description: 'The One who is Generous in giving plenty without any return.'),
  AllahName(number: 17, arabic: 'الرَّزَّاقُ', transliteration: 'Ar Razzaaq', meaning: 'The Sustainer', description: 'The One who creates all means of nourishment and provides sustenance to every living creature.'),
  AllahName(number: 18, arabic: 'الْفَتَّاحُ', transliteration: 'Al Fattaah', meaning: 'The Opener', description: 'The One who opens for His slaves the closed worldly and religious matters.'),
  AllahName(number: 19, arabic: 'اَلْعَلِيمُ', transliteration: "Al 'Aleem", meaning: 'The Knower of All', description: 'The Knowledgeable; The One nothing is absent from His knowledge.'),
  AllahName(number: 20, arabic: 'الْقَابِضُ', transliteration: 'Al Qaabid', meaning: 'The Constrictor', description: 'The One who constricts the sustenance by His wisdom and takes souls at the time of death.'),
  AllahName(number: 21, arabic: 'الْبَاسِطُ', transliteration: 'Al Baasit', meaning: 'The Reliever / Expander', description: 'The One who expands and amplifies provision and joy by His generosity and mercy.'),
  AllahName(number: 22, arabic: 'الْخَافِضُ', transliteration: 'Al Khaafid', meaning: 'The Abaser', description: 'The One who lowers whoever He willed by His Destruction and humbles the tyrants.'),
  AllahName(number: 23, arabic: 'الرَّافِعُ', transliteration: "Ar Raafi'", meaning: 'The Exalter', description: 'The One who elevates whoever He wills in rank, honor, and closeness to Him.'),
  AllahName(number: 24, arabic: 'الْمُعِزُّ', transliteration: "Al Mu'iz", meaning: 'The Bestower of Honors', description: 'He gives esteem and dignity to whoever He wills; hence there is no one to degrade Him.'),
  AllahName(number: 25, arabic: 'المُذِلُّ', transliteration: 'Al Mudhil', meaning: 'The Humiliator', description: 'The One who degrades whoever He wills among the arrogant; hence there is no one to give them esteem.'),
  AllahName(number: 26, arabic: 'السَّمِيعُ', transliteration: "As Samee'", meaning: 'The Hearer of All', description: 'The One who Hears all things that are heard by His Eternal Hearing without an ear or instrument.'),
  AllahName(number: 27, arabic: 'الْبَصِيرُ', transliteration: 'Al Baseer', meaning: 'The Seer of All', description: 'The One who Sees all things that are seen by His Eternal Seeing without a pupil or any other instrument.'),
  AllahName(number: 28, arabic: 'الْحَكَمُ', transliteration: 'Al Hakam', meaning: 'The Judge', description: 'He is the Ruler and His judgment is His Word, which cannot be overturned.'),
  AllahName(number: 29, arabic: 'الْعَدْلُ', transliteration: "Al 'Adl", meaning: 'The Just', description: 'The One who is entitled to do what He does with complete justice and fairness.'),
  AllahName(number: 30, arabic: 'اللَّطِيفُ', transliteration: 'Al Lateef', meaning: 'The Subtle One', description: 'The Most Gentle who knows the finest subtleties of all affairs and shows kindness to His servants.'),
  AllahName(number: 31, arabic: 'الْخَبِيرُ', transliteration: 'Al Khabeer', meaning: 'The All-Aware', description: 'The One who knows the truth and inner reality of every hidden thing.'),
  AllahName(number: 32, arabic: 'الْحَلِيمُ', transliteration: 'Al Haleem', meaning: 'The Forebearing', description: 'The One who delays the punishment for those who deserve it and then He might forgive them.'),
  AllahName(number: 33, arabic: 'الْعَظِيمُ', transliteration: "Al 'Azeem", meaning: 'The Magnificent', description: 'The One deserving the attributes of Exaltment, Glory, Extolment, and Purity from all imperfection.'),
  AllahName(number: 34, arabic: 'الْغَفُورُ', transliteration: 'Al Ghafoor', meaning: 'The Forgiver and Hider of Faults', description: 'The One who forgives abundantly and conceals the faults of His servants.'),
  AllahName(number: 35, arabic: 'الشَّكُورُ', transliteration: 'Ash Shakoor', meaning: 'The Rewarder of Thankfulness', description: 'The One who gives a lot of reward for a little obedience.'),
  AllahName(number: 36, arabic: 'الْعَلِيُّ', transliteration: "Al 'Aliyy", meaning: 'The Highest', description: 'The One who is clear from the attributes of the creatures in His loftiness and perfection.'),
  AllahName(number: 37, arabic: 'الْكَبِيرُ', transliteration: 'Al Kabeer', meaning: 'The Greatest', description: 'The One who is greater than everything in status and exalted above any comparison.'),
  AllahName(number: 38, arabic: 'الْحَفِيظُ', transliteration: 'Al Hafeez', meaning: 'The Preserver', description: 'The One who protects whatever and whoever He willed to protect.'),
  AllahName(number: 39, arabic: 'المُقيِت', transliteration: 'Al Muqeet', meaning: 'The Nourisher', description: 'The One who has the Power and provides nourishment and strength to all creation.'),
  AllahName(number: 40, arabic: 'الْحسِيبُ', transliteration: 'Al Haseeb', meaning: 'The Accounter / Sufficient', description: 'The One who gives the satisfaction, suffices His servants, and takes account of all deeds.'),
  AllahName(number: 41, arabic: 'الْجَلِيلُ', transliteration: 'Al Jaleel', meaning: 'The Mighty / Majestic', description: 'The One who is attributed with greatness of Power and Glory of status.'),
  AllahName(number: 42, arabic: 'الْكَرِيمُ', transliteration: 'Al Kareem', meaning: 'The Generous', description: 'The One who is clear from abjectness and gives abundantly without even being asked.'),
  AllahName(number: 43, arabic: 'الرَّقِيبُ', transliteration: 'Ar Raqeeb', meaning: 'The Watchful One', description: 'The One that nothing is absent from Him; hence its meaning is related to the attribute of Knowledge.'),
  AllahName(number: 44, arabic: 'الْمُجِيبُ', transliteration: 'Al Mujeeb', meaning: 'The Responder to Prayer', description: 'The One who answers the one in need if he asks Him and rescues the yearner if he calls upon Him.'),
  AllahName(number: 45, arabic: 'الْوَاسِعُ', transliteration: "Al Waasi'", meaning: 'The All-Comprehending', description: 'The Knowledgeable and Boundless whose mercy and provision encompass all things.'),
  AllahName(number: 46, arabic: 'الْحَكِيمُ', transliteration: 'Al Hakeem', meaning: 'The Perfectly Wise', description: 'The One who is correct in His doings and places everything in its rightful place.'),
  AllahName(number: 47, arabic: 'الْوَدُودُ', transliteration: 'Al Wadood', meaning: 'The Loving One', description: 'The One who loves His believing slaves and His believing slaves love Him.'),
  AllahName(number: 48, arabic: 'الْمَجِيدُ', transliteration: 'Al Majeed', meaning: 'The Majestic One', description: 'The One who is with Power, High Status, Compassion, Generosity and Kindness.'),
  AllahName(number: 49, arabic: 'الْبَاعِثُ', transliteration: "Al Baa'ith", meaning: 'The Resurrector', description: 'The One who resurrects His slaves after death for reward and/or punishment.'),
  AllahName(number: 50, arabic: 'الشَّهِيدُ', transliteration: 'Ash Shaheed', meaning: 'The Witness', description: 'The One who nothing is absent from Him and who witnesses everything across the universe.'),
  AllahName(number: 51, arabic: 'الْحَقُّ', transliteration: 'Al Haqq', meaning: 'The Truth', description: 'The One who truly exists and whose existence and promise are undeniably true.'),
  AllahName(number: 52, arabic: 'الْوَكِيلُ', transliteration: 'Al Wakeel', meaning: 'The Trustee', description: 'The One who gives the satisfaction and can be relied upon in all matters.'),
  AllahName(number: 53, arabic: 'الْقَوِيُّ', transliteration: 'Al Qawiyy', meaning: 'The Possessor of All Strength', description: 'The One with the complete Power that is never touched by weakness.'),
  AllahName(number: 54, arabic: 'الْمَتِينُ', transliteration: 'Al Mateen', meaning: 'The Forceful One / Firm', description: 'The One with extreme Power which is un-interrupted and He does not get tired.'),
  AllahName(number: 55, arabic: 'الْوَلِيُّ', transliteration: 'Al Waliyy', meaning: 'The Protecting Friend', description: 'The Supporter, Guardian, and loving Protector of the righteous believers.'),
  AllahName(number: 56, arabic: 'الْحَمِيدُ', transliteration: 'Al Hameed', meaning: 'The Praiseworthy', description: 'The praised One who deserves to be praised in every state and circumstance.'),
  AllahName(number: 57, arabic: 'الْمُحْصِي', transliteration: 'Al Muhsi', meaning: 'The Appraiser / Counter', description: 'The One who the count of things are known to Him down to the smallest atom.'),
  AllahName(number: 58, arabic: 'الْمُبْدِئُ', transliteration: 'Al Mubdi', meaning: 'The Originator', description: 'The One who started the human being and all creation without any prior model.'),
  AllahName(number: 59, arabic: 'الْمُعِيدُ', transliteration: "Al Mu'eed", meaning: 'The Restorer', description: 'The One who brings back the creatures after death on the Day of Resurrection.'),
  AllahName(number: 60, arabic: 'الْمُحْيِي', transliteration: 'Al Muhyi', meaning: 'The Giver of Life', description: 'The One who took out a living human from seminal fluid and gives life to dead hearts.'),
  AllahName(number: 61, arabic: 'اَلْمُمِيتُ', transliteration: 'Al Mumeet', meaning: 'The Taker of Life', description: 'The One who renders the living dead and decrees death for every soul.'),
  AllahName(number: 62, arabic: 'الْحَيُّ', transliteration: 'Al Haiyy', meaning: 'The Ever-Living One', description: 'The One attributed with a life that is unlike our life and is not that of a combination of soul, flesh or blood.'),
  AllahName(number: 63, arabic: 'الْقَيُّومُ', transliteration: 'Al Qayyoom', meaning: 'The Self-Existing One', description: 'The One who remains and does not end, and by Whom all creation stands and is sustained.'),
  AllahName(number: 64, arabic: 'الْوَاجِدُ', transliteration: 'Al Waajid', meaning: 'The Finder / Resourceful', description: 'The Rich who is never poor and lacks nothing whatsoever.'),
  AllahName(number: 65, arabic: 'الْمَاجِدُ', transliteration: 'Al Maajid', meaning: 'The Glorious', description: 'The One who is Majid in His nobility, honor, and boundless generosity.'),
  AllahName(number: 66, arabic: 'الْوَاحِدُ', transliteration: 'Al Waahid', meaning: 'The Unique / One', description: 'The One without a partner in His Essence, Attributes, or Actions.'),
  AllahName(number: 67, arabic: 'اَلاَحَدُ', transliteration: 'Al Ahad', meaning: 'The Indivisible One', description: 'The One who is unique in His unity and cannot be divided or equaled.'),
  AllahName(number: 68, arabic: 'الصَّمَدُ', transliteration: 'As Samad', meaning: 'The Satisfier of All Needs', description: 'The Master who is relied upon in matters and reverted to in ones needs.'),
  AllahName(number: 69, arabic: 'الْقَادِرُ', transliteration: 'Al Qaadir', meaning: 'The All-Powerful', description: 'The One attributed with Power over everything without any effort.'),
  AllahName(number: 70, arabic: 'الْمُقْتَدِرُ', transliteration: 'Al Muqtadir', meaning: 'The Creator of All Power', description: 'The One with the perfect Power that nothing is withheld from Him.'),
  AllahName(number: 71, arabic: 'الْمُقَدِّمُ', transliteration: 'Al Muqaddim', meaning: 'The Expediter', description: 'The One who puts things in their right places; He makes ahead what He wills.'),
  AllahName(number: 72, arabic: 'الْمُؤَخِّرُ', transliteration: "Al Mu'akhkhir", meaning: 'The Delayer', description: 'The One who puts things in their right places; He delays what He wills by His wisdom.'),
  AllahName(number: 73, arabic: 'الأَوَّلُ', transliteration: 'Al Awwal', meaning: 'The First', description: 'The One whose Existence is without a beginning.'),
  AllahName(number: 74, arabic: 'الآخِرُ', transliteration: 'Al Aakhir', meaning: 'The Last', description: 'The One whose Existence is without an end.'),
  AllahName(number: 75, arabic: 'الظَّاهِرُ', transliteration: 'Az Zaahir', meaning: 'The Manifest One', description: 'The One that nothing is above Him and nothing is underneath Him, manifest through His signs.'),
  AllahName(number: 76, arabic: 'الْبَاطِنُ', transliteration: 'Al Baatin', meaning: 'The Hidden One', description: 'The One who is hidden from physical sight in this world yet closer to all things by His knowledge.'),
  AllahName(number: 77, arabic: 'الْوَالِي', transliteration: 'Al Waali', meaning: 'The Protecting Ruler', description: 'The One who owns things and manages them across the heavens and the earth.'),
  AllahName(number: 78, arabic: 'الْمُتَعَالِي', transliteration: "Al Muta'aali", meaning: 'The Supreme One', description: 'The One who is clear from the attributes of the creation and exalted above all.'),
  AllahName(number: 79, arabic: 'الْبَرُّ', transliteration: 'Al Barr', meaning: 'The Doer of Good', description: 'The One who is kind to His creatures, who covered them with His sustenance and specified whoever He willed among them by His support.'),
  AllahName(number: 80, arabic: 'التَّوَابُ', transliteration: 'At Tawwaab', meaning: 'The Guide to Repentance', description: 'The One who grants repentance to whoever He willed among His creatures and accepts it from them.'),
  AllahName(number: 81, arabic: 'الْمُنْتَقِمُ', transliteration: 'Al Muntaqim', meaning: 'The Avenger', description: 'The One who victoriously prevails over His enemies and punishes them for their sins.'),
  AllahName(number: 82, arabic: 'العَفُوُّ', transliteration: "Al 'Afuww", meaning: 'The Pardoner', description: 'The One with wide forgiveness who completely erases sins and faults.'),
  AllahName(number: 83, arabic: 'الرَّؤُوفُ', transliteration: "Ar Ra'oof", meaning: 'The Compassionate', description: 'The One with extreme Mercy. The Mercy of Allah is His will to endow upon whoever He willed among His creatures.'),
  AllahName(number: 84, arabic: 'مَالِكُ الْمُلْكِ', transliteration: 'Maalik-ul-Mulk', meaning: 'The Owner of All Sovereignty', description: 'The One who controls the Dominion and gives dominion to whoever He willed.'),
  AllahName(number: 85, arabic: 'ذُوالْجَلَالِ وَالإكْرَامِ', transliteration: 'Dhul-Jalaali Wal-Ikraam', meaning: 'The Lord of Majesty and Bounty', description: 'The One who deserves to be Exalted and not denied, and who honors His sincere servants.'),
  AllahName(number: 86, arabic: 'الْمُقْسِطُ', transliteration: 'Al Muqsit', meaning: 'The Equitable One', description: 'The One who is Just in His judgment and takes justice for the oppressed.'),
  AllahName(number: 87, arabic: 'الْجَامِعُ', transliteration: "Al Jaami'", meaning: 'The Gatherer', description: 'The One who gathers the creatures on a day that there is no doubt about, that is the Day of Judgment.'),
  AllahName(number: 88, arabic: 'الْغَنِيُّ', transliteration: 'Al Ghaniyy', meaning: 'The Rich One / Self-Sufficient', description: 'The One who does not need the creation while all of creation is in complete need of Him.'),
  AllahName(number: 89, arabic: 'الْمُغْنِي', transliteration: 'Al Mughni', meaning: 'The Enricher', description: 'The One who satisfies the necessities of the creatures and enriches whom He wills.'),
  AllahName(number: 90, arabic: 'اَلْمَانِعُ', transliteration: "Al Maani'", meaning: 'The Preventer of Harm', description: 'The Supporter who protects and prevents harm from reaching His servants.'),
  AllahName(number: 91, arabic: 'الضَّارَّ', transliteration: 'Ad Daarr', meaning: 'The Creator of The Harmful', description: 'The One who makes harm reach to whoever He willed and benefit to whoever He willed.'),
  AllahName(number: 92, arabic: 'النَّافِعُ', transliteration: "An Naafi'", meaning: 'The Creator of Good', description: 'The One who creates all good and grants benefit to whoever He wills.'),
  AllahName(number: 93, arabic: 'النُّورُ', transliteration: 'An Noor', meaning: 'The Light', description: 'The One who guides and illuminates the heavens, the earth, and the hearts of believers.'),
  AllahName(number: 94, arabic: 'الْهَادِي', transliteration: 'Al Haadi', meaning: 'The Guide', description: 'The One whom with His Guidance His believers were guided, and with His Guidance the living beings have been guided to what is beneficial for them.'),
  AllahName(number: 95, arabic: 'الْبَدِيعُ', transliteration: "Al Badi'", meaning: 'The Originator / Incomparable', description: 'The One who created the creation and formed it without any preceding example.'),
  AllahName(number: 96, arabic: 'اَلْبَاقِي', transliteration: 'Al Baaqi', meaning: 'The Everlasting One', description: 'The One that the state of non-existence is impossible for Him.'),
  AllahName(number: 97, arabic: 'الْوَارِثُ', transliteration: 'Al Waarith', meaning: 'The Inheritor of All', description: 'The One whose Existence remains after all creatures perish.'),
  AllahName(number: 98, arabic: 'الرَّشِيدُ', transliteration: 'Ar Rasheed', meaning: 'The Righteous Teacher', description: 'The One who guides all creation to the right path and manages affairs with perfect wisdom.'),
  AllahName(number: 99, arabic: 'الصَّبُورُ', transliteration: 'As Saboor', meaning: 'The Patient One', description: 'The One who does not quickly punish the sinners and gives them time to repent.'),
];
