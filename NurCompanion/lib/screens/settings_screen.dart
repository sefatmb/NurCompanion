import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../services/arabic_font_settings.dart';
import '../services/prayer_settings.dart';
import '../services/reciter_settings.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/arabic_font_picker.dart';
import '../widgets/prayer_settings_sheet.dart';
import '../widgets/reciter_picker.dart';
import 'notification_settings_screen.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF336B79);
const Color _cream = Color(0xFFF7F4EB);
const Color _brown = Color(0xFFA57D5C);
const Color _textDark = Color(0xFF1F1F1F);

const TextStyle _headingStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
  color: _teal,
  fontFamily: 'Inter',
);

const TextStyle _titleStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w700,
  color: _textDark,
  fontFamily: 'Inter',
);

const TextStyle _subStyle = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w500,
  color: Color(0xFF3A3A3A),
  height: 1.3,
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
const _AppIcon _arrowIcon = _AppIcon(Icons.chevron_right);

// One icon per setting (same ones the screens used in their app bars)
const _AppIcon _prayerIcon =
    _AppIcon(Icons.tune, svg: 'assets/icons/settings.svg');
const _AppIcon _alarmIcon = _AppIcon(Icons.alarm, svg: 'assets/icons/bell.svg');
const _AppIcon _fontIcon =
    _AppIcon(Icons.text_fields, svg: 'assets/icons/font.svg');
const _AppIcon _reciterIcon = _AppIcon(Icons.record_voice_over_outlined);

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

/// The Settings tab: every setting from across the app in one place.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  PrayerSettings _prayer = const PrayerSettings();

  @override
  void initState() {
    super.initState();
    ReciterSettings.instance.load(); // so the reciter row shows the saved one
    _loadPrayerSettings();
    // keep the summary right if the settings are changed elsewhere
    prayerSettingsChanged.addListener(_loadPrayerSettings);
  }

  @override
  void dispose() {
    prayerSettingsChanged.removeListener(_loadPrayerSettings);
    super.dispose();
  }

  Future<void> _loadPrayerSettings() async {
    final s = await PrayerSettings.load();
    if (!mounted) return;
    setState(() => _prayer = s);
  }

  Future<void> _openPrayerSettings() async {
    final applied = await showPrayerSettingsSheet(context);
    if (applied) _loadPrayerSettings();
  }

  void _openAlarms() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
    );
  }

  String _fontName(Object? key) {
    for (final f in ArabicFontSettings.fonts) {
      if (f.key == key) return f.name;
    }
    return '';
  }

  String _reciterName(Object? folder) {
    for (final r in ReciterSettings.reciters) {
      if (r.folder == folder) return r.name;
    }
    return '';
  }

  // ---------- Styling pieces ----------

  /// One tappable row: cream badge, title, optional current value, arrow.
  Widget _row({
    required _AppIcon icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: _cream,
                shape: BoxShape.circle,
              ),
              child: _iconWidget(icon, size: 22, color: _brown),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: _titleStyle),
                  if (subtitle != null && subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(subtitle, style: _subStyle),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            _iconWidget(_arrowIcon, size: 24, color: _teal),
          ],
        ),
      ),
    );
  }

  /// A heading with one white card holding that section's rows.
  Widget _section(String heading, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 4, 12),
          child: Text(heading, style: _headingStyle),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 70,
                      endIndent: 16,
                      color: Colors.black12,
                    ),
                  rows[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Screen ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Settings'),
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
      ),
      body: TabSwipe(
        currentIndex: 4,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                _section('Prayer Times', [
                  _row(
                    icon: _prayerIcon,
                    title: 'Calculation method',
                    subtitle:
                        '${_prayer.methodName} · ${_prayer.hanafi ? "Hanafi" : "Standard"} Asr',
                    onTap: _openPrayerSettings,
                  ),
                ]),
                _section('Alarms & Notifications', [
                  _row(
                    icon: _alarmIcon,
                    title: 'Alarms & notifications',
                    subtitle: 'Prayer, jamaat, Sehri and Iftar alerts',
                    onTap: _openAlarms,
                  ),
                ]),
                _section('Arabic & Quran', [
                  ValueListenableBuilder(
                    valueListenable: ArabicFontSettings.instance.fontKey,
                    builder: (context, key, _) => _row(
                      icon: _fontIcon,
                      title: 'Arabic font',
                      subtitle: _fontName(key),
                      onTap: () => showArabicFontPicker(context),
                    ),
                  ),
                  ValueListenableBuilder(
                    valueListenable: ReciterSettings.instance.folder,
                    builder: (context, folder, _) => _row(
                      icon: _reciterIcon,
                      title: 'Quran reciter',
                      subtitle: _reciterName(folder),
                      onTap: () => showReciterPicker(context),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
      // Same bar as the home page, with the Settings tab highlighted
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
    );
  }
}