import 'package:flutter/material.dart';

// Same teal as the rest of the app
const Color _teal = Color(0xFF336B79);

/// Shown right after the app opens: teal background with the app name.
/// It can run startup work ([onStart]) while it is on screen, then fades
/// into [next] (the home screen) once BOTH the work and the minimum
/// display time are done.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.next,
    this.onStart,
    this.duration = const Duration(milliseconds: 1500),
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
    return const Scaffold(
      backgroundColor: _teal,
      body: Center(
        child: Text(
          'NurCompanion',
          style: TextStyle(
            color: Colors.white,
            fontSize: 40,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }
}