import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../widgets/app_bottom_nav.dart';
import '../data/collection_guides.dart';
import 'collection_guide_screen.dart';
import 'names_of_allah_screen.dart';
import 'hajj_umrah_screen.dart';

// Same palette as the other screens
const Color _teal = Color(0xFF336B79);
const Color _cream = Color(0xFFF7F4EB);
const Color _brown = Color(0xFFA57D5C);
const Color _textDark = Color(0xFF1F1F1F);

const TextStyle _titleStyle = TextStyle(
  fontSize: 17,
  fontWeight: FontWeight.w700,
  color: _textDark,
  fontFamily: 'Inter',
);

const TextStyle _subtitleStyle = TextStyle(
  fontSize: 13.5,
  fontWeight: FontWeight.w600,
  color: Color(0xFF6B6B6B),
  height: 1.35,
  fontFamily: 'Inter',
);

const TextStyle _groupHeadingStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.bold,
  color: _teal,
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
const _AppIcon _namesIcon = _AppIcon(Icons.wb_sunny_outlined, svg: "assets/icons/name.svg");
const _AppIcon _hajjIcon = _AppIcon(Icons.mosque, svg: "assets/icons/kaaba.svg");
const _AppIcon _arrowIcon =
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

class CollectionsScreen extends StatelessWidget {
  const CollectionsScreen({super.key});

  /// One big tappable card: cream badge, title, one-line description, arrow.
  Widget _collectionCard({
    required _AppIcon icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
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
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: _cream,
                    shape: BoxShape.circle,
                  ),
                  child: _iconWidget(icon, size: 26, color: _brown),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: _titleStyle),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(subtitle, style: _subtitleStyle),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _iconWidget(_arrowIcon, size: 24, color: _teal),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _groupHeading(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 18, 8, 12),
      child: Text(text, style: _groupHeadingStyle),
    );
  }

  /// Card for one of the reading guides (pillars, wudu, prophets, months).
  Widget _guideCard(BuildContext context, CollectionGuide guide) {
    return _collectionCard(
      icon: _AppIcon(guide.fallbackIcon, svg: guide.svgIcon),
      title: guide.title,
      subtitle: guide.subtitle,
      onTap: () => _push(context, CollectionGuideScreen(guide: guide)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Collections'),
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
        currentIndex: 3,
        child: Align(
          alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _groupHeading('Know your faith'),
              _guideCard(context, pillarsGuide),
              _collectionCard(
                icon: _namesIcon,
                title: '99 Names of Allah',
                subtitle: 'Their meanings and what they teach us',
                onTap: () => _push(context, const NamesOfAllahScreen()),
              ),
              _guideCard(context, prophetsGuide),

              _groupHeading('Worship and practice'),
              _guideCard(context, wuduGuide),
              _collectionCard(
                icon: _hajjIcon,
                title: 'Hajj and Umrah',
                subtitle: 'Step-by-step guides and how to prepare',
                onTap: () => _push(context, const HajjUmrahScreen()),
              ),
              _guideCard(context, monthsGuide),

              const SizedBox(height: 8),
              collectionsGuidelineFooter(),
            ],
          ),
        ),
      ),
    ),
      // Same bar as the home page, with the Collections tab highlighted
    bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }
}