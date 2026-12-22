import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/nur_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'morning_athkar_screen.dart';
import 'evening_athkar_screen.dart';
import 'sleep_athkar_screen.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF16968A);
const Color _cream = Color(0xFFF4F8F7);
const Color _brown = Color(0xFF16968A);
const Color _textDark = Color(0xFF1E2A29);

const TextStyle _titleStyle = TextStyle(
  fontSize: 17,
  fontWeight: FontWeight.w700,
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

const _AppIcon _backIcon =
    _AppIcon(Icons.arrow_back, svg: 'assets/icons/back.svg');
const _AppIcon _arrowIcon =
    _AppIcon(Icons.chevron_right, svg: 'assets/icons/front.svg');
const _AppIcon _morningIcon =
    _AppIcon(Icons.wb_sunny_outlined, svg: 'assets/icons/sun.svg');
const _AppIcon _eveningIcon =
    _AppIcon(Icons.wb_cloudy_outlined, svg: 'assets/icons/cloud.svg');
const _AppIcon _sleepIcon =
    _AppIcon(Icons.nightlight_round, svg: 'assets/icons/moon.svg');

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

class AthkarSelectionScreen extends StatelessWidget {
  const AthkarSelectionScreen({super.key});

  /// One big tappable card: cream badge, title, arrow.
  Widget _zikrCard({
    required _AppIcon icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kCardRadius),
        boxShadow: kCardShadow,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(kCardRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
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
                  child: _iconWidget(icon, size: 26, color: _brown),
                ),
                const SizedBox(width: 16),
                Expanded(child: Text(title, style: _titleStyle)),
                _iconWidget(_arrowIcon, size: 24, color: _teal),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Daily Zikr'),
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
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              // --- Morning Zikr ---
              _zikrCard(
                icon: _morningIcon,
                title: 'Morning Zikr',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MorningAthkarScreen(),
                    ),
                  );
                },
              ),

              // --- Evening Zikr ---
              _zikrCard(
                icon: _eveningIcon,
                title: 'Evening Zikr',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EveningAthkarScreen(),
                    ),
                  );
                },
              ),

              // --- Sleep Zikr ---
              _zikrCard(
                icon: _sleepIcon,
                title: 'Sleep Zikr',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SleepAthkarScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}