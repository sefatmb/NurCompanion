import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/nur_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

import '../data/daily_content.dart';
import '../db/quran_database.dart';
import '../models/athkar_model.dart';
import '../models/ayah.dart';
import '../models/surah.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/arabic_text.dart';
import 'collection_guide_screen.dart'
    show GuideReference, guideReferenceChip, collectionsGuidelineFooter;
import 'duas_screen.dart';
import 'names_of_allah_screen.dart';
import 'reader_screen.dart';
import 'tasbeeh_screen.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF16968A);
const Color _cream = Color(0xFFF4F8F7);
const Color _brown = Color(0xFF16968A);
const Color _textDark = Color(0xFF1E2A29);
const Color _textSoft = Color(0xFF3D4A49);

const TextStyle _headingStyle = TextStyle(
  fontSize: 17,
  fontWeight: FontWeight.w700,
  color: Color(0xFF1E2A29),
  fontFamily: 'Inter',
);

const TextStyle _bodyStyle = TextStyle(
  fontSize: 15,
  fontWeight: FontWeight.w600,
  color: _textSoft,
  height: 1.5,
  fontFamily: 'Inter',
);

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
const _AppIcon _arrowIcon =
    _AppIcon(Icons.arrow_forward, svg: 'assets/icons/front.svg');
const _AppIcon _tasbeehIcon =
    _AppIcon(Icons.touch_app_outlined, svg: 'assets/icons/tasbeeh.svg');
const _AppIcon _calendarIcon =
    _AppIcon(Icons.calendar_month_outlined, svg: 'assets/icons/calendar.svg');
const _AppIcon _ayahIcon = _AppIcon(Icons.menu_book, svg: 'assets/icons/quran.svg');
const _AppIcon _hadithIcon = _AppIcon(Icons.format_quote_outlined);
const _AppIcon _duaIcon = _AppIcon(Icons.volunteer_activism_outlined, svg: 'assets/icons/dua.svg');
const _AppIcon _nameIcon = _AppIcon(Icons.auto_awesome_outlined, svg: 'assets/icons/name.svg');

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

/// Today's Islamic date, the next important days, a tasbeeh shortcut and
/// daily reminders (ayah, hadith, dua, name of Allah) that change at midnight.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen>
    with WidgetsBindingObserver {
  late int _day; // the day the cards were picked for
  Surah? _ayahSurah;
  Ayah? _ayah;
  late List<UpcomingEvent> _events;
  late final List<Athkar> _duas = allDuas();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pickForToday();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Back in the app on a new day: pick new cards.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && dayNumber() != _day) {
      setState(_pickForToday);
    }
  }

  void _pickForToday() {
    _day = dayNumber();
    _events = upcomingIslamicEvents(count: 3);
    _ayah = null;
    _ayahSurah = null;
    _loadAyah();
  }

  Future<void> _loadAyah() async {
    final (surahNo, ayahNo) = dailyAyahs[pickForToday(dailyAyahs.length)];
    try {
      final db = QuranDatabase.instance;
      await db.ensureLoaded(); // only does work on the very first run
      final surah = await db.getSurah(surahNo);
      final ayahs = await db.getAyahs(surahNo);
      if (!mounted || ayahNo > ayahs.length) return;
      setState(() {
        _ayahSurah = surah;
        _ayah = ayahs[ayahNo - 1];
      });
    } catch (_) {
      // Quran data not ready: the card keeps its loading state.
    }
  }

  /// The data glues the Bismillah onto ayah 1 of most surahs (as in the reader).
  String _cleanArabic(Ayah a) {
    if (a.ayahNumber == 1 && a.surahNumber != 1 && a.surahNumber != 9) {
      final words = a.textArabic.split(' ');
      if (words.length > 4) return words.skip(4).join(' ');
    }
    return a.textArabic;
  }

  void _push(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  // ---------- Styling pieces ----------

  BoxDecoration _cardDecoration({Color color = Colors.white}) => BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: kCardShadow,
      );

  /// White card with a small label at the top; tappable if [onTap] is set.
  Widget _dailyCard({
    required _AppIcon icon,
    required String label,
    String? trailingLabel,
    required List<Widget> children,
    VoidCallback? onTap,
    String? actionText,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: _cardDecoration(),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kCardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                      child: _iconWidget(icon, size: 18, color: _brown),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _brown,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                    if (trailingLabel != null)
                      Text(
                        trailingLabel,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF7E8C8A),
                          fontFamily: 'Inter',
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                ...children,
                if (actionText != null) ...[
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        actionText,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _teal,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(width: 6),
                      _iconWidget(_arrowIcon, size: 18, color: _teal),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Cards ----------

  String _countdownText(int days) => switch (days) {
        0 => 'Today',
        1 => 'Tomorrow',
        _ => 'In $days days',
      };

  /// Teal card: Hijri date, Gregorian date and the next important days.
  Widget _islamicDateCard() {
    final now = DateTime.now();
    final hijri = HijriCalendar.fromDate(now);
    final next = _events.isEmpty ? null : _events.first;
    final later = _events.skip(1).toList();

    final white = Colors.white;
    final soft = Colors.white.withValues(alpha: 0.85);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: _cardDecoration(),
      child: NurHeaderBackground(
      borderRadius: BorderRadius.circular(kCardRadius),
      skylineHeight: 56,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconWidget(_calendarIcon, size: 18, color: soft),
              const SizedBox(width: 8),
              Text(
                DateFormat('EEEE, d MMMM y').format(now),
                style: TextStyle(
                  color: soft,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${hijri.hDay} ${hijri.getLongMonthName()} ${hijri.hYear} AH',
            style: TextStyle(
              color: white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              fontFamily: 'Inter',
            ),
          ),
          if (next != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          next.daysAway == 0 ? 'Today' : 'Coming up',
                          style: TextStyle(
                            color: soft,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Inter',
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          next.event.name,
                          style: TextStyle(
                            color: white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Inter',
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          next.event.note,
                          style: TextStyle(
                            color: soft,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    children: [
                      Text(
                        next.daysAway <= 1 ? '' : '${next.daysAway}',
                        style: TextStyle(
                          color: white,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          height: 1.1,
                          fontFamily: 'Inter',
                        ),
                      ),
                      Text(
                        next.daysAway <= 1
                            ? _countdownText(next.daysAway)
                            : 'days',
                        style: TextStyle(
                          color: soft,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          for (final e in later)
            Padding(
              padding: const EdgeInsets.only(top: 10, left: 4, right: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      e.event.name,
                      style: TextStyle(
                        color: white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                  Text(
                    '${DateFormat('d MMM').format(e.date)}  ·  ${_countdownText(e.daysAway)}',
                    style: TextStyle(
                      color: soft,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Text(
            'Dates are calculated and may differ by a day with the moon sighting in your country.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.35,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
      ),
    );
  }

  /// Row card that opens the tasbeeh counter.
  Widget _tasbeehCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: _cardDecoration(),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kCardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _push(const TasbeehScreen()),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                  ),
                  child: _iconWidget(_tasbeehIcon, size: 26, color: _brown),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tasbeeh Counter',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: _textDark,
                          fontFamily: 'Inter',
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Count your dhikr. Your counters are saved.',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6E7C7A),
                          fontFamily: 'Inter',
                        ),
                      ),
                    ],
                  ),
                ),
                _iconWidget(_arrowIcon, size: 24, color: _teal),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ayahCard() {
    final ayah = _ayah;
    final surah = _ayahSurah;
    if (ayah == null || surah == null) {
      return _dailyCard(
        icon: _ayahIcon,
        label: 'Ayah of the Day',
        children: const [
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: CircularProgressIndicator(color: _teal),
            ),
          ),
        ],
      );
    }
    return _dailyCard(
      icon: _ayahIcon,
      label: 'Ayah of the Day',
      trailingLabel: '${surah.nameEnglish} ${surah.number}:${ayah.ayahNumber}',
      actionText: 'Read in the Quran',
      onTap: () => _push(ReaderScreen(
        surah: surah,
        initialAyah: ayah.ayahNumber,
        rememberPosition: false, // keep the user's "Continue reading" spot
      )),
      children: [
        SizedBox(
          width: double.infinity,
          child: ArabicText(
            _cleanArabic(ayah),
            fontSize: 24,
            height: 1.8,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
        const SizedBox(height: 12),
        Text(ayah.textEnglish, style: _bodyStyle),
      ],
    );
  }

  Widget _hadithCard() {
    final h = dailyHadiths[pickForToday(dailyHadiths.length, offset: 7)];
    return _dailyCard(
      icon: _hadithIcon,
      label: 'Hadith of the Day',
      children: [
        const Text(
          'The Prophet ﷺ said:',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: _teal,
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '"${h.text}"',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.italic,
            color: _textDark,
            height: 1.5,
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Narrated by ${h.narrator}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF7E8C8A),
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 10),
        guideReferenceChip(context, GuideReference(h.reference, h.url)),
      ],
    );
  }

  Widget _duaCard() {
    final dua = _duas[pickForToday(_duas.length, offset: 13)];
    return _dailyCard(
      icon: _duaIcon,
      label: 'Dua of the Day',
      actionText: 'Open in Duas',
      onTap: () => _push(DuaScreen(initialDuaId: dua.id)),
      children: [
        if (dua.duaName.isNotEmpty) ...[
          Text(
            dua.duaName,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _textDark,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          width: double.infinity,
          child: ArabicText(
            dua.textArabic,
            fontSize: 22,
            height: 1.8,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
        const SizedBox(height: 10),
        Text(dua.translation, style: _bodyStyle),
      ],
    );
  }

  Widget _nameCard() {
    final name = allahNames[pickForToday(allahNames.length, offset: 29)];
    return _dailyCard(
      icon: _nameIcon,
      label: 'Name of Allah',
      trailingLabel: '${name.number} of 99',
      actionText: 'Read more',
      onTap: () => _push(NamesOfAllahScreen(initialNumber: name.number)),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.transliteration,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _teal,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    name.meaning,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _textDark,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ArabicText(
              name.arabic,
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: _textDark,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(name.description, style: _bodyStyle),
      ],
    );
  }

  // ---------- Screen ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Discover'),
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
      ),
      body: TabSwipe(
        currentIndex: 2,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                _islamicDateCard(),
                _tasbeehCard(),
                const Padding(
                  padding: EdgeInsets.fromLTRB(8, 22, 8, 12),
                  child: Text("Today's reminders", style: _headingStyle),
                ),
                _ayahCard(),
                _hadithCard(),
                _duaCard(),
                _nameCard(),
                const SizedBox(height: 4),
                collectionsGuidelineFooter(
                  'Daily reminders are prepared in line with the guidance of the '
                  'Quran (quran.com) and authentic hadith (sunnah.com). They change '
                  'every day at midnight.',
                ),
              ],
            ),
          ),
        ),
      ),
      // Same bar as the home page, with the Discover tab highlighted
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }
}
