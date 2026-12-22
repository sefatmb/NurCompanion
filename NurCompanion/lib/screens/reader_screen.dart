import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:just_audio/just_audio.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import '../db/quran_database.dart';
import '../models/ayah.dart';
import '../models/surah.dart';
import '../services/audio_download_service.dart';
import '../services/reciter_settings.dart';
import '../widgets/reciter_picker.dart';
import '../widgets/arabic_text.dart';
import '../widgets/arabic_font_picker.dart';
import '../widgets/nur_ui.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF16968A);
const Color _cream = Color(0xFFF4F8F7);
const Color _greenTint = Color(0xFFE2F3F1);
const Color _textDark = Color(0xFF1E2A29);

const TextStyle _titleStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: _textDark,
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

// App bar
const _AppIcon _backIcon =
    _AppIcon(Icons.arrow_back, svg: 'assets/icons/back.svg');
const _AppIcon _reciterIcon = _AppIcon(Icons.record_voice_over_outlined);
const _AppIcon _fontIcon =
    _AppIcon(Icons.text_fields, svg: 'assets/icons/font.svg');
const _AppIcon _downloadIcon = _AppIcon(Icons.download, svg: 'assets/icons/download.svg');
const _AppIcon _downloadedIcon = _AppIcon(Icons.download_done, svg: 'assets/icons/downloaded.svg');
const _AppIcon _cancelIcon = _AppIcon(Icons.close, svg: 'assets/icons/x.svg');

// Player bar
const _AppIcon _prevIcon = _AppIcon(Icons.skip_previous, svg: 'assets/icons/previous.svg');
const _AppIcon _nextIcon = _AppIcon(Icons.skip_next, svg: 'assets/icons/next.svg');
const _AppIcon _playBigIcon = _AppIcon(Icons.play_circle_filled, svg: 'assets/icons/play.svg');
const _AppIcon _pauseBigIcon = _AppIcon(Icons.pause_circle_filled, svg: 'assets/icons/pause.svg');

// Ayah card
const _AppIcon _playIcon = _AppIcon(Icons.play_circle_outline, svg: 'assets/icons/play.svg');
const _AppIcon _pauseIcon = _AppIcon(Icons.pause_circle_outline, svg: 'assets/icons/pause.svg');
const _AppIcon _bookmarkOnIcon = _AppIcon(Icons.bookmark);
const _AppIcon _bookmarkOffIcon = _AppIcon(Icons.bookmark_border);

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

/// The teal app bar shared by the loading state and the reader itself.
AppBar _buildAppBar(
  BuildContext context,
  String title, {
  List<Widget> actions = const [],
}) {
  return AppBar(
    title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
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
    actions: actions,
  );
}

class ReaderScreen extends StatefulWidget {
  final Surah surah;
  final int? initialAyah;

  /// false when opened just to show one ayah (e.g. Ayah of the Day), so it
  /// doesn't replace the "Continue reading" position.
  final bool rememberPosition;
  const ReaderScreen({
    super.key,
    required this.surah,
    this.initialAyah,
    this.rememberPosition = true,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  late final PageController _pageController;
  late final ValueNotifier<int> _current;
  List<Surah> _surahs = [];
  int? _initialAyah;

  @override
  void initState() {
    super.initState();
    _current = ValueNotifier(widget.surah.number);
    _initialAyah = widget.initialAyah;
    _pageController = PageController(initialPage: widget.surah.number - 1);
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    final surahs = await QuranDatabase.instance.getSurahs();
    if (!mounted) return;
    setState(() => _surahs = surahs);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _current.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_surahs.isEmpty) {
      return Scaffold(
        backgroundColor: _cream,
        appBar: _buildAppBar(
          context,
          '${widget.surah.number}. ${widget.surah.nameEnglish}',
        ),
        body: const Center(child: CircularProgressIndicator(color: _teal)),
      );
    }
    return PageView.builder(
      controller: _pageController,
      itemCount: _surahs.length,
      onPageChanged: (i) {
        _current.value = i + 1;
        // the jump-to-ayah only applies to the surah that was opened
        if (i + 1 != widget.surah.number) _initialAyah = null;
      },
      itemBuilder: (context, i) {
        final s = _surahs[i];
        return SurahReaderPage(
          key: ValueKey(s.number),
          surah: s,
          current: _current,
          initialAyah: s.number == widget.surah.number ? _initialAyah : null,
          rememberPosition: widget.rememberPosition,
        );
      },
    );
  }
}


class SurahReaderPage extends StatefulWidget {
  final Surah surah;
  final int? initialAyah; // jump to this ayah on open
  final ValueNotifier<int> current; // surah number the swiper is showing
  final bool rememberPosition; // save for "Continue reading"
  const SurahReaderPage({
    super.key,
    required this.surah,
    required this.current,
    this.initialAyah,
    this.rememberPosition = true,
  });

  @override
  State<SurahReaderPage> createState() => _SurahReaderPageState();
}

class _SurahReaderPageState extends State<SurahReaderPage> {
  final ItemScrollController _scrollController = ItemScrollController();
  final ItemPositionsListener _positionsListener =
      ItemPositionsListener.create();
  final AudioDownloadService _audio = AudioDownloadService.instance;
  final AudioPlayer _player = AudioPlayer();

  StreamSubscription<ProcessingState>? _stateSub;
  StreamSubscription<bool>? _playingSub;

  List<Ayah> _ayahs = [];
  Set<int> _bookmarked = {};
  bool _loading = true;
  bool _downloaded = false;
  bool _isPlaying = false;
  bool _inBismillah = false; // true while the bismillah audio is playing
  int? _playingAyah; // ayah number currently loaded in the player
  int _topIndex = 0;
  Timer? _saveTimer; // waits for scrolling to settle before saving

  static const String _bismillah = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ';

  // Surah 1 has the bismillah as ayah 1, surah 9 has none.
  bool get _showBismillahHeader =>
      widget.surah.number != 1 && widget.surah.number != 9;
  int get _headerCount => _showBismillahHeader ? 1 : 0;

  @override
  void initState() {
    super.initState();
    _positionsListener.itemPositions.addListener(_onPositionsChanged);
    widget.current.addListener(_onCurrentChanged);
    _audio.progressOf(widget.surah.number).addListener(_onDownloadChanged);
    ReciterSettings.instance.folder.addListener(_onReciterChanged);

    _stateSub = _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) _onAudioFinished();
    });
    _playingSub = _player.playingStream.listen((playing) {
      if (mounted) setState(() => _isPlaying = playing);
    });

    _load();
    _checkDownloaded();
  }

  Future<void> _load() async {
    final ayahs = await QuranDatabase.instance.getAyahs(widget.surah.number);
    final marks =
        await QuranDatabase.instance.getBookmarkedAyahs(widget.surah.number);
    if (!mounted) return;
    setState(() {
      _ayahs = ayahs;
      _bookmarked = marks;
      _loading = false;
      if (widget.initialAyah != null && widget.initialAyah! > 1) {
        _topIndex = widget.initialAyah! - 1 + _headerCount;
      }
    });
    _saveLastRead(); // opening a surah counts as reading it
  }

  bool get _isCurrent => widget.current.value == widget.surah.number;

  /// Remembers the top ayah on screen for "Continue reading".
  /// Only the surah currently shown by the swiper is saved.
  void _saveLastRead() {
    _saveTimer?.cancel();
    if (!widget.rememberPosition || _ayahs.isEmpty || !_isCurrent) return;
    final index = (_topIndex - _headerCount).clamp(0, _ayahs.length - 1);
    QuranDatabase.instance.saveLastRead(widget.surah.number, index + 1);
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), _saveLastRead);
  }

  Future<void> _checkDownloaded() async {
    final d = await _audio.isDownloaded(widget.surah);
    if (!mounted) return;
    setState(() => _downloaded = d);
  }

  // When a download finishes or is cancelled (progress back to null),
  // re-check what is actually on disk.
  void _onDownloadChanged() {
    if (_audio.progressOf(widget.surah.number).value == null) {
      _checkDownloaded();
    }
  }

  void _onPositionsChanged() {
    final positions = _positionsListener.itemPositions.value;
    if (positions.isEmpty) return;
    final visible = positions.where((p) => p.itemTrailingEdge > 0);
    if (visible.isEmpty) return;
    _topIndex = visible.map((p) => p.index).reduce((a, b) => a < b ? a : b);
    _scheduleSave();
  }

  // New reciter: stop playing and re-check what is downloaded for them.
  Future<void> _onReciterChanged() async {
    await _stopPlayback();
    await _checkDownloaded();
  }

  // Stop the audio as soon as the user swipes to another surah.
  // Swiped onto this surah: it becomes the one to continue.
  void _onCurrentChanged() {
    if (widget.current.value != widget.surah.number && _playingAyah != null) {
      _stopPlayback();
    }
    if (_isCurrent) _scheduleSave();
  }

  @override
  void dispose() {
    _positionsListener.itemPositions.removeListener(_onPositionsChanged);
    widget.current.removeListener(_onCurrentChanged);
    _audio.progressOf(widget.surah.number).removeListener(_onDownloadChanged);
    ReciterSettings.instance.folder.removeListener(_onReciterChanged);
    _stateSub?.cancel();
    _playingSub?.cancel();
    _player.dispose(); // also stops playback when leaving the screen
    _saveLastRead(); // final position (also cancels a pending save)
    super.dispose();
  }

  // ---------- Playback ----------

  /// The ayah at the top of the screen (where the user is reading).
  int _startAyah() {
    final n = _topIndex - _headerCount + 1;
    return n.clamp(1, _ayahs.length);
  }

  /// Plays an ayah. For ayah 1 of surahs that need it, the bismillah audio
  /// plays first, then _onAudioFinished moves on to the ayah itself.
  Future<void> _playAyah(int ayahNumber, {bool withBismillah = true}) async {
    if (!_downloaded) {
      _snack("Download this surah's audio first to listen.");
      return;
    }
    if (ayahNumber < 1 || ayahNumber > _ayahs.length) return;

    final playBismillah =
        withBismillah && ayahNumber == 1 && _showBismillahHeader;
    final file = playBismillah
        ? await _audio.bismillahFile()
        : await _audio.ayahFile(widget.surah.number, ayahNumber);

    if (!await file.exists()) {
      _snack('Audio file missing. Delete and download the audio again.');
      return;
    }
    if (!mounted) return;

    setState(() {
      _playingAyah = ayahNumber;
      _inBismillah = playBismillah;
    });
    _scrollToIndex(playBismillah ? 0 : ayahNumber - 1 + _headerCount);

    try {
      await _player.setFilePath(file.path);
      _player.play();
    } catch (e) {
      if (e is PlayerInterruptedException) return; // user skipped quickly
      _snack('Could not play this ayah.');
    }
  }

  void _onAudioFinished() {
    final current = _playingAyah;
    if (current == null) return;

    // Bismillah just ended: now play ayah 1 itself.
    if (_inBismillah) {
      _playAyah(1, withBismillah: false);
      return;
    }

    if (current < _ayahs.length) {
      _playAyah(current + 1);
    } else {
      // end of the surah
      _player.stop();
      if (mounted) {
        setState(() {
          _playingAyah = null;
          _inBismillah = false;
          _isPlaying = false;
        });
      }
    }
  }

  void _togglePlayPause() {
    if (_playingAyah == null) {
      _playAyah(_startAyah());
    } else if (_isPlaying) {
      _player.pause();
    } else {
      _player.play();
    }
  }

  void _next() {
    final c = _playingAyah;
    if (c != null && c < _ayahs.length) _playAyah(c + 1);
  }

  void _previous() {
    final c = _playingAyah;
    if (c != null && c > 1) _playAyah(c - 1);
  }

  Future<void> _stopPlayback() async {
    await _player.stop();
    if (!mounted) return;
    setState(() {
      _playingAyah = null;
      _inBismillah = false;
      _isPlaying = false;
    });
  }

  void _scrollToIndex(int index) {
    if (!_scrollController.isAttached) return;
    _scrollController.scrollTo(
      index: index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  // ---------- Other actions ----------

  // The data source glues the bismillah onto ayah 1 of most surahs.
  String _cleanArabic(Ayah a) {
    if (_showBismillahHeader && a.ayahNumber == 1) {
      final words = a.textArabic.split(' ');
      if (words.length > 4) return words.skip(4).join(' ');
    }
    return a.textArabic;
  }

  Future<void> _toggleBookmark(int ayahNumber) async {
    final nowOn = await QuranDatabase.instance
        .toggleBookmark(widget.surah.number, ayahNumber);
    setState(() {
      if (nowOn) {
        _bookmarked.add(ayahNumber);
      } else {
        _bookmarked.remove(ayahNumber);
      }
    });
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _startDownload() async {
    try {
      await _audio.downloadSurah(widget.surah);
      if (mounted) _snack('Audio downloaded');
    } catch (e) {
      if (mounted) _snack(AudioDownloadService.friendlyError(e));
    }
  }

  Future<void> _deleteAudio() async {
    await _stopPlayback();
    await _audio.deleteSurah(widget.surah.number);
    await _checkDownloaded();
    if (mounted) _snack('Audio deleted');
  }

  // ---------- UI ----------

  Widget _buildAudioButton() {
    return ValueListenableBuilder<double?>(
      valueListenable: _audio.progressOf(widget.surah.number),
      builder: (context, progress, _) {
        if (progress != null) {
          return IconButton(
            tooltip: 'Cancel download',
            onPressed: () => _audio.cancel(widget.surah.number),
            icon: SizedBox(
              width: 26,
              height: 26,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 3,
                    color: _teal,
                    backgroundColor: AppColors.primaryLight,
                  ),
                  _iconWidget(_cancelIcon, size: 14, color: AppColors.textDark),
                ],
              ),
            ),
          );
        }
        if (_downloaded) {
          return PopupMenuButton<String>(
            tooltip: 'Audio downloaded',
            icon: _iconWidget(_downloadedIcon, size: 24, color: _teal),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onSelected: (v) {
              if (v == 'delete') _deleteAudio();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'delete',
                child: Text('Delete audio', style: _titleStyle),
              ),
            ],
          );
        }
        return IconButton(
          icon: _iconWidget(_downloadIcon, size: 24, color: AppColors.textDark),
          tooltip: 'Download audio',
          onPressed: _startDownload,
        );
      },
    );
  }

  /// Bottom bar with previous / play / next and the current ayah.
  Widget _buildPlayerBar() {
    final hasCurrent = _playingAyah != null;
    final sideColor = hasCurrent ? _teal : Colors.black26;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1, // shrink to the bar's height, don't fill the screen
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: _iconWidget(_prevIcon, size: 32, color: sideColor),
                    tooltip: 'Previous ayah',
                    onPressed: hasCurrent ? _previous : null,
                  ),
                  IconButton(
                    icon: _iconWidget(
                      _isPlaying ? _pauseBigIcon : _playBigIcon,
                      size: 52,
                      color: _teal,
                    ),
                    tooltip: _isPlaying ? 'Pause' : 'Play',
                    onPressed: _togglePlayPause,
                  ),
                  IconButton(
                    icon: _iconWidget(_nextIcon, size: 32, color: sideColor),
                    tooltip: 'Next ayah',
                    onPressed: hasCurrent ? _next : null,
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      hasCurrent
                          ? (_inBismillah
                              ? 'Bismillah'
                              : 'Ayah $_playingAyah / ${_ayahs.length}')
                          : 'Tap play to listen',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3D4A49),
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

  /// One ayah: number badge, play and bookmark buttons, Arabic, English.
  Widget _buildAyahCard(Ayah a) {
    final isMarked = _bookmarked.contains(a.ayahNumber);
    final isPlayingThis = _playingAyah == a.ayahNumber && !_inBismillah;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPlayingThis ? _greenTint : Colors.white,
        borderRadius: BorderRadius.circular(kCardRadius),
        border: Border.all(
          color: isPlayingThis ? _teal : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: kCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // Ayah number in a star
              NurNumberMedallion(a.ayahNumber, size: 38, filled: isPlayingThis),
              const Spacer(),
              IconButton(
                icon: _iconWidget(
                  isPlayingThis && _isPlaying ? _pauseIcon : _playIcon,
                  size: 28,
                  color: _teal,
                ),
                tooltip: isPlayingThis && _isPlaying ? 'Pause' : 'Play ayah',
                onPressed: () {
                  if (isPlayingThis && _isPlaying) {
                    _player.pause();
                  } else if (isPlayingThis) {
                    _player.play();
                  } else {
                    _playAyah(a.ayahNumber);
                  }
                },
              ),
              IconButton(
                icon: _iconWidget(
                  isMarked ? _bookmarkOnIcon : _bookmarkOffIcon,
                  size: 26,
                  color: _teal,
                ),
                tooltip: isMarked ? 'Remove bookmark' : 'Bookmark',
                onPressed: () => _toggleBookmark(a.ayahNumber),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ArabicText(
            _cleanArabic(a),
            fontSize: 26,
            height: 2.0,
            color: _textDark,
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 10),
          Text(
            a.textEnglish,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF3D4A49),
              height: 1.5,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }

  /// Teal card at the top: surah name, meaning, verse count and Bismillah.
  Widget _buildSurahHeader({required bool withBismillah}) {
    final s = widget.surah;
    final white70 = Colors.white.withValues(alpha: 0.8);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: NurHeaderBackground(
        borderRadius: BorderRadius.circular(24),
        skylineHeight: 56,
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
        child: Column(
          children: [
            Text(
              s.nameEnglish,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              s.meaning,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: white70,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 14),
            Container(height: 1, width: 180, color: Colors.white.withValues(alpha: 0.35)),
            const SizedBox(height: 12),
            Text(
              '${s.revelationType.toUpperCase()}  •  ${s.ayahCount} VERSES',
              style: TextStyle(
                color: white70,
                fontSize: 12.5,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
            ),
            if (withBismillah) ...[
              const SizedBox(height: 16),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _inBismillah ? 1 : 0.92,
                child: ArabicText(
                  _bismillah,
                  fontSize: 26,
                  height: 1.6,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.surah;
    return Scaffold(
      backgroundColor: _cream,
      appBar: _buildAppBar(
        context,
        '${s.number}. ${s.nameEnglish}',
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
          _buildAudioButton(),
        ],
      ),
      bottomNavigationBar: _downloaded ? _buildPlayerBar() : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _teal))
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: ScrollablePositionedList.builder(
                  itemScrollController: _scrollController,
                  itemPositionsListener: _positionsListener,
                  initialScrollIndex: _topIndex,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  itemCount: _ayahs.length + _headerCount,
                  itemBuilder: (context, i) {
                    if (_showBismillahHeader && i == 0) {
                      return _buildSurahHeader(withBismillah: true);
                    }
                    // Surahs without a Bismillah row still get the header
                    if (i == 0) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildSurahHeader(withBismillah: false),
                          _buildAyahCard(_ayahs[0]),
                        ],
                      );
                    }
                    return _buildAyahCard(_ayahs[i - _headerCount]);
                  },
                ),
              ),
            ),
    );
  }
}