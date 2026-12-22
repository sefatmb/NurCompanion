import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_theme.dart';
import '../screens/collections_screen.dart';
import '../screens/quran_screen.dart';
import '../screens/discover_screen.dart';
import '../screens/settings_screen.dart';

const Color _teal = AppColors.primary;

// Tab icons and labels, in order. Change an svg path here to change it everywhere.
const List<(String, String)> _tabs = [
  ('assets/icons/home.svg', 'Home'),
  ('assets/icons/quran.svg', 'Quran'),
  ('assets/icons/discover.svg', 'Discover'),
  ('assets/icons/collection.svg', 'Collections'),
  ('assets/icons/settings2.svg', 'Settings'),
];

/// The screen for a tab, or null if that tab has no screen yet.
/// When Discover or Settings get a screen, add it here: tapping the tab
/// and swiping to it will both start working.
Widget? _screenFor(int index) {
  return switch (index) {
    1 => const QuranScreen(),
    2 => const DiscoverScreen(),
    3 => const CollectionsScreen(),
    4 => const SettingsScreen(),
    _ => null, // Discover and Settings have no screen yet
  };
}

/// Moves from tab [from] to tab [to]. Used by both the bottom bar taps and
/// the swipe gesture, so they always behave the same.
void goToTab(BuildContext context, int from, int to) {
  if (to == from) return;

  // Home: go back to the first screen
  if (to == 0) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    return;
  }

  final target = _screenFor(to);
  if (target == null) return;

  final route = MaterialPageRoute<void>(builder: (_) => target);
  if (from == 0) {
    // From Home: stack on top, so Back returns to Home
    Navigator.push(context, route);
  } else {
    // From another tab: swap, so screens don't pile up
    Navigator.pushReplacement(context, route);
  }
}

/// Wrap a tab screen's body in this to swipe between tabs:
/// swipe left for the next tab, swipe right for the previous one.
/// Tabs without a screen yet are skipped. [currentIndex] is the tab this
/// screen belongs to (0 Home, 1 Quran, 2 Discover, 3 Collections, 4 Settings).
class TabSwipe extends StatelessWidget {
  const TabSwipe({super.key, required this.currentIndex, required this.child});

  final int currentIndex;
  final Widget child;

  // How fast the swipe has to be, so slow drags and taps don't trigger it
  static const double _minVelocity = 300;

  int? _nextTab() {
    for (var i = currentIndex + 1; i < _tabs.length; i++) {
      if (_screenFor(i) != null) return i;
    }
    return null;
  }

  int? _previousTab() {
    for (var i = currentIndex - 1; i >= 1; i--) {
      if (_screenFor(i) != null) return i;
    }
    return currentIndex > 0 ? 0 : null; // fall back to Home
  }

  void _onDragEnd(BuildContext context, DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final int? target;
    if (velocity <= -_minVelocity) {
      target = _nextTab(); // finger moved left
    } else if (velocity >= _minVelocity) {
      target = _previousTab(); // finger moved right
    } else {
      target = null;
    }
    if (target != null) goToTab(context, currentIndex, target);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (details) => _onDragEnd(context, details),
      child: child,
    );
  }
}

/// The app's bottom bar. [currentIndex] is the tab to highlight in teal:
/// 0 Home, 1 Quran, 2 Discover, 3 Collections, 4 My Profile.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  // Inactive tabs: the same muted grey for icon and label.
  static const Color _inactive = AppColors.textMuted;

  @override
  Widget build(BuildContext context) {
    // White bar with a soft shadow above it (no Material tint).
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: (i) => goToTab(context, currentIndex, i),
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      elevation: 0,
      selectedItemColor: _teal,
      unselectedItemColor: _inactive, // label text; icons are coloured below
      selectedFontSize: 12,
      unselectedFontSize: 12,
      selectedLabelStyle:
          const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
      unselectedLabelStyle:
          const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
      items: [
        for (final tab in _tabs)
          BottomNavigationBarItem(
            // Same padding as the active pill, so icons don't jump.
            icon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
              child: SvgPicture.asset(
                tab.$1,
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(_inactive, BlendMode.srcIn),
              ),
            ),
            activeIcon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: SvgPicture.asset(
                tab.$1,
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(_teal, BlendMode.srcIn),
              ),
            ),
            label: tab.$2,
          ),
      ],
      ),
    );
  }
}