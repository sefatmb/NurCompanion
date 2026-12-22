import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart' show kAppName;
import '../widgets/nur_ui.dart';

/// Shown right after the app opens: teal background with the app name.
/// It can run startup work ([onStart]) while it is on screen, then fades
/// into [next] (the home screen) once BOTH the work and the minimum
/// display time are done.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.next,
    this.onStart,
    this.duration = const Duration(milliseconds: 1200),
  });

  /// The screen to open when the splash is done.
  final Widget next;

  /// Startup work to run while the splash is showing (optional).
  final Future<void> Function()? onStart;

  /// The shortest time the title stays on screen.
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    final startup = widget.onStart?.call() ?? Future<void>.value();
    await Future.wait([
      Future<void>.delayed(widget.duration),
      // a failing startup task must never keep the user on the splash
      startup.catchError((_) {}),
    ]);
    _goNext();
  }

  void _goNext() {
    if (!mounted) return;
    // pushReplacement: the home screen becomes the first route, so the
    // Home tab's "go back to the first screen" still lands on it.
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => widget.next,
        transitionDuration: const Duration(milliseconds: 400),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NurHeaderBackground(
        showMoon: true,
        skylineHeight: MediaQuery.sizeOf(context).height * 0.22,
        child: Center(
        // Fades and rises in gently while the app starts.
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  'assets/icons/mosque.svg',
                  width: 46,
                  height: 46,
                  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                kAppName,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                  fontFamily: 'Inter',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your daily Islamic companion',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Inter',
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}