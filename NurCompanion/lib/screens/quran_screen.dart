import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/nur_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../db/quran_database.dart';
import '../models/surah.dart';
import 'bookmarks_screen.dart';
import 'reader_screen.dart';
import '../services/reciter_settings.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/reciter_picker.dart';
import '../widgets/arabic_text.dart';
import '../widgets/arabic_font_picker.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF16968A);
const Color _cream = Color(0xFFF4F8F7);
const Color _textDark = Color(0xFF1E2A29);
const Color _textSoft = Color(0xFF3D4A49);
const Color _brown = Color(0xFF16968A);

const TextStyle _titleStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w700,
  color: _textDark,
  fontFamily: 'Inter',
);

const TextStyle _subStyle = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w600,
  color: _textSoft,
  height: 1.35,
  fontFamily: 'Inter',
);

// ===================================================================
// ICONS
// To use your own svg, add  svg: 'assets/icons/your_file.svg'  to a line.
// Without it, the Material icon is used.
// ===================================================================
class _AppIcon {
  const _AppIcon(this.fallback, {this.svg});

  final IconData fallback;
  final String? svg;
}

const _AppIcon _backIcon =
    _AppIcon(Icons.arrow_back, svg: 'assets/icons/back.svg');
const _AppIcon _reciterIcon = _AppIcon(Icons.record_voice_over_outlined);
const _AppIcon _fontIcon = _AppIcon(Icons.text_fields, svg: 'assets/icons/font.svg');
const _AppIcon _bookmarksIcon = _AppIcon(Icons.bookmarks_outlined);
const _AppIcon _continueIcon = _AppIcon(Icons.menu_book);
const _AppIcon _searchIcon = _AppIcon(Icons.search, svg: 'assets/icons/search.svg');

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

class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  List<Surah> _surahs = [];
  Map<String, int>? _lastRead;
  bool _loading = true;

  String _searchQuery = '';
  bool get _isSearching => _searchQuery.trim().isNotEmpty;

  List<Surah> get _filteredSurahs {
    if (!_isSearching) return _surahs;
    final raw = _searchQuery.trim();
    final query = raw.toLowerCase();
    return _surahs.where((s) {
      return s.number.toString().contains(query) ||
          s.nameEnglish.toLowerCase().contains(query) ||
          s.meaning.toLowerCase().contains(query) ||
          s.nameArabic.contains(raw);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    QuranDatabase.instance.lastRead.addListener(_onLastReadChanged);
    _load();
  }

  @override
  void dispose() {
    QuranDatabase.instance.lastRead.removeListener(_onLastReadChanged);
    super.dispose();
  }

  // A new reading spot was saved (the reader saves as you scroll and when
  // it closes). The reader may save while its page is being torn down, so
  // update on the next microtask rather than in the middle of that.
  void _onLastReadChanged() {
    Future.microtask(() {
      if (!mounted) return;
      setState(() => _lastRead = QuranDatabase.instance.lastRead.value);
    });
  }

  Future<void> _load() async {
    await ReciterSettings.instance.load();
    await QuranDatabase.instance.ensureLoaded(); // only does work on first run
    final surahs = await QuranDatabase.instance.getSurahs();
    final last = await QuranDatabase.instance.getLastRead();
    if (!mounted) return;
    setState(() {
      _surahs = surahs;
      _lastRead = last;
      _loading = false;
    });
  }

  Future<void> _refreshLastRead() async {
    final last = await QuranDatabase.instance.getLastRead();
    if (!mounted) return;
    setState(() => _lastRead = last);
  }

  Future<void> _open(Surah s, {int? ayah}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReaderScreen(surah: s, initialAyah: ayah),
      ),
    );
    _refreshLastRead();
  }

  // ---------- Styling pieces ----------

  /// White rounded card with the app's soft shadow and a tap ripple.
  Widget _card({
    required Widget child,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: kCardShadow,
      ),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(kCardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: child,
          ),
        ),
      ),
    );
  }

  /// White search bar, same look as the Names of Allah screen.
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(kCardRadius),
          boxShadow: kCardShadow,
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
              fontWeight: FontWeight.w500,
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
    );
  }

  /// One surah: number badge, names, Arabic name.
  Widget _surahCard(Surah s) {
    return _card(
      onTap: () => _open(s),
      child: Row(
        children: [
          NurNumberMedallion(s.number, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.nameEnglish, style: _titleStyle),
                const SizedBox(height: 2),
                Text(
                  '${s.meaning} • ${s.revelationType} • ${s.ayahCount} ayahs',
                  style: _subStyle,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ArabicText(s.nameArabic, fontSize: 20, color: _teal),
        ],
      ),
    );
  }

  /// "Last read" banner: teal with the skyline, like the Home header.
  Widget _buildContinueCard() {
    final surah = _surahs[_lastRead!['surah']! - 1];
    final ayah = _lastRead!['ayah']!;
    final radius = BorderRadius.circular(kCardRadius);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(borderRadius: radius, boxShadow: kCardShadow),
      child: NurHeaderBackground(
        borderRadius: radius,
        skylineHeight: 54,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _open(surah, ayah: ayah),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 14, 18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _iconWidget(_continueIcon, size: 16, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              'Last read',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.85),
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          surah.nameEnglish,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontFamily: 'Inter',
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Ayah $ayah of ${surah.ayahCount}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.85),
                            fontFamily: 'Inter',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Continue',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _teal,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Screen ----------

  @override
  Widget build(BuildContext context) {
    final hasContinue = _lastRead != null && !_isSearching;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Quran'),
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
            icon: _iconWidget(_reciterIcon, size: 24, color: AppColors.textDark),
            tooltip: 'Reciter',
            onPressed: () => showReciterPicker(context),
          ),
          IconButton(
            icon: _iconWidget(_fontIcon, size: 24, color: AppColors.textDark),
            tooltip: 'Arabic font',
            onPressed: () => showArabicFontPicker(context),
          ),
          IconButton(
            icon: _iconWidget(_bookmarksIcon, size: 24, color: AppColors.textDark),
            tooltip: 'Bookmarks',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BookmarksScreen()),
              );
            },
          ),
        ],
      ),
      body: TabSwipe(
        currentIndex: 1,
        child: _loading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: _teal),
                  SizedBox(height: 16),
                  Text(
                    'Preparing Quran...',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _textDark,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            )
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  children: [
                    _buildSearchBar(),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final surahs = _filteredSurahs;
                          if (surahs.isEmpty) {
                            return const Center(
                              child: Text(
                                'No surah found matching your search.',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: _textSoft,
                                  fontFamily: 'Inter',
                                ),
                              ),
                            );
                          }
                          return ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            itemCount: surahs.length + (hasContinue ? 1 : 0),
                            itemBuilder: (context, i) {
                              if (hasContinue && i == 0) {
                                return _buildContinueCard();
                              }
                              return _surahCard(surahs[hasContinue ? i - 1 : i]);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ),
      // Same bar as the home page, with the Quran tab highlighted
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
    );
  }
}