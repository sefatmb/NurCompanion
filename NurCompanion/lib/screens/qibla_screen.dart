import 'dart:math' as math;
import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../widgets/nur_ui.dart';

// Same palette as the dashboard and notifications screen
const Color _teal = Color(0xFF16968A);
const Color _cream = Color(0xFFF4F8F7);
const Color _brown = Color(0xFF16968A);
const Color _green = Color(0xFF3E8E5B);
const Color _textDark = Color(0xFF1E2A29);

const TextStyle _titleStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: _textDark,
  fontFamily: 'Inter',
);

const TextStyle _valueStyle = TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.w700,
  color: _textDark,
  fontFamily: 'Inter',
);

const TextStyle _captionStyle = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w600,
  color: Color(0xFF3D4A49),
  fontFamily: 'Inter',
);

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double? _qiblaBearing; // degrees clockwise from true north
  double? _distanceKm; // straight-line distance to the Kaaba
  String? _error;

  // ---- Layout switch ----
  // true: in landscape the compass sits beside the info card.
  // false: landscape stays a single scrolling column like portrait.
  static const bool _sideBySideInLandscape = true;

  // ---- Dial layout settings: edit these ----
  // Radius: 1.0 = on the ring, smaller = toward the centre, larger = outside the ring
  static const double _nRadius = 0.72;
  static const double _eRadius = 0.72;
  static const double _sRadius = 0.72;
  static const double _wRadius = 0.72;
  static const double _qiblaRadius = 0.45;
  static const double _qiblaIconRotation = 278; // degrees, clockwise is +

  // Extra nudge in pixels (x: right is +, y: down is +)
  static const Offset _nOffset = Offset(0, 0);
  static const Offset _eOffset = Offset(0, 0);
  static const Offset _sOffset = Offset(0, 0);
  static const Offset _wOffset = Offset(0, 0);
  static const Offset _qiblaOffset = Offset(0, 0);

  @override
  void initState() {
    super.initState();
    _loadQibla();
  }

  Future<void> _loadQibla() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() => _error = 'Please turn on location services.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() => _error = 'Location permission is required.');
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      final coordinates = Coordinates(position.latitude, position.longitude);
      final bearing = Qibla.qibla(coordinates);
      final distance = _kmToKaaba(position.latitude, position.longitude);

      if (!mounted) return;
      setState(() {
        _qiblaBearing = bearing;
        _distanceKm = distance;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not get location: $e');
    }
  }

  /// Great-circle distance from a point to the Kaaba, in kilometres.
  static double _kmToKaaba(double lat, double lng) {
    const kaabaLat = 21.4225, kaabaLng = 39.8262, earthKm = 6371.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(kaabaLat - lat);
    final dLng = rad(kaabaLng - lng);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat)) * math.cos(rad(kaabaLat)) * math.pow(math.sin(dLng / 2), 2);
    return earthKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  String get _distanceText {
    final km = _distanceKm;
    if (km == null) return '--';
    final whole = km.round().toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+$)'),
          (m) => '${m[1]},',
        );
    return '$whole km';
  }

  // ---------- Screen ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        title: const Text('Qibla'),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: SvgPicture.asset(
            'assets/icons/back.svg',
            width: 24,
            height: 24,
            colorFilter: const ColorFilter.mode(AppColors.textDark, BlendMode.srcIn),
          ),
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
        ),
        titleTextStyle: const TextStyle(
            color: AppColors.textDark,
            fontSize: 19,
            fontWeight: FontWeight.w700,
            fontFamily: 'Inter',
          ),
      ),
      body: _error != null
          ? _messageView(_error!)
          : _qiblaBearing == null
              ? _loadingView()
              : _buildCompass(_qiblaBearing!),
    );
  }

  Widget _loadingView() {
    return const Center(child: CircularProgressIndicator(color: _teal));
  }

  /// Centered white card used for errors and "no sensor" messages.
  Widget _messageView(String text) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: _card(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.explore_off, color: _brown, size: 40),
                const SizedBox(height: 12),
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: _titleStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// White rounded card with the app's soft shadow.
  Widget _card({required Widget child, EdgeInsets? padding}) {
    return SizedBox(
      width: double.infinity,
      child: NurCard(padding: padding ?? const EdgeInsets.all(20), child: child),
    );
  }

  /// Teal panel with the skyline that holds the compass, like the Home header.
  Widget _tealPanel(Widget child) {
    return NurHeaderBackground(
      borderRadius: BorderRadius.circular(28),
      skylineHeight: 60,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 26),
      child: child,
    );
  }

  Widget _buildCompass(double qibla) {
    return StreamBuilder<CompassEvent>(
      stream: FlutterCompass.events,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _messageView('Compass error.');
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _loadingView();
        }

        final rawHeading = snapshot.data?.heading;
        if (rawHeading == null) {
          return _messageView('This device has no compass sensor.');
        }

        final heading = (rawHeading + 360) % 360;
        // How far the phone's top is from the Qibla, in -180..180
        final diff = ((qibla - heading + 540) % 360) - 180;
        final aligned = diff.abs() < 3;
        final color = aligned ? _green : _teal;

        return LayoutBuilder(
          builder: (context, c) {
            final isLandscape = c.maxWidth > c.maxHeight;
            final isTablet = MediaQuery.of(context).size.shortestSide >= 600;
            final maxDial = isTablet ? 460.0 : 340.0;

            // ---- Landscape: compass on the left, info on the right ----
            if (isLandscape && _sideBySideInLandscape) {
              // the pointer above the dial adds about 16% to the height
              final fitHeight = (c.maxHeight - 100) / 1.16;
              final size = math.min(
                math.min(fitHeight, c.maxWidth * 0.45),
                maxDial,
              ).clamp(160.0, maxDial);

              return Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: _tealPanel(_compassWithPointer(size, heading, qibla, color)),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(8, 16, 20, 16),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _statusPill(aligned, color),
                              const SizedBox(height: 16),
                              _infoCard(heading, qibla),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            // ---- Portrait (and landscape if side-by-side is off) ----
            final size = math.min(c.maxWidth - 96, maxDial).clamp(200.0, maxDial);

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(kPagePadding, 16, kPagePadding, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _tealPanel(
                        Column(
                          children: [
                            _statusPill(aligned, color, onTeal: true),
                            const SizedBox(height: 16),
                            _compassWithPointer(size, heading, qibla, color),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _infoCard(heading, qibla),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ---------- Pieces ----------

  /// "Turn until..." / "You are facing the Qibla" message.
  Widget _statusPill(bool aligned, Color color, {bool onTeal = false}) {
    // On the teal panel: see-through white, or solid white once aligned.
    final fill = onTeal
        ? Colors.white.withValues(alpha: aligned ? 1 : 0.18)
        : color.withValues(alpha: 0.12);
    final text = onTeal && !aligned ? Colors.white : color;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(24),
        border: onTeal ? null : Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        aligned ? 'You are facing the Qibla' : 'Turn until the mosque is at the top',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: text,
          fontFamily: 'Inter',
        ),
      ),
    );
  }

  /// Heading / Qibla values and the hint, in one white card.
  Widget _infoCard(double heading, double qibla) {
    return _card(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: _stat('Heading', '${heading.toStringAsFixed(0)}°')),
              Container(width: 1, height: 44, color: Colors.black12),
              Expanded(child: _stat('Qibla', '${qibla.toStringAsFixed(0)}°')),
              Container(width: 1, height: 44, color: Colors.black12),
              Expanded(child: _stat('To Kaaba', _distanceText)),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Colors.black12),
          const SizedBox(height: 14),
          const Text(
            'Hold the phone flat until the arrow points to the Mosque symbol.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _textDark,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: _captionStyle),
        const SizedBox(height: 4),
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: _valueStyle)),
      ],
    );
  }

  /// Fixed pointer on top, rotating dial underneath. Everything scales with size.
  Widget _compassWithPointer(
    double size,
    double heading,
    double qibla,
    Color color,
  ) {
    final s = size / 300; // 300 was the original dial size

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // fixed pointer showing where the phone is facing
        CustomPaint(
          size: Size(24 * s, 34 * s),
          painter: const _PointerPainter(Colors.white),
        ),
        SizedBox(height: 8 * s),
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: kCardShadow,
          ),
          child: Transform.rotate(
            angle: -heading * math.pi / 180,
            child: Stack(
              children: [
                // ring + tick marks
                Positioned.fill(
                  child: CustomPaint(
                    painter: _DialPainter(color: color, scale: s),
                  ),
                ),
                _dialMarker(
                  0,
                  Text(
                    'N',
                    style: TextStyle(
                      fontSize: 22 * s,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFC0392B),
                      fontFamily: 'Inter',
                    ),
                  ),
                  radius: _nRadius,
                  offset: _nOffset,
                  upright: heading,
                ),
                _dialMarker(
                  90,
                  _directionLetter('E', s),
                  radius: _eRadius,
                  offset: _eOffset,
                  upright: heading,
                ),
                _dialMarker(
                  180,
                  _directionLetter('S', s),
                  radius: _sRadius,
                  offset: _sOffset,
                  upright: heading,
                ),
                _dialMarker(
                  270,
                  _directionLetter('W', s),
                  radius: _wRadius,
                  offset: _wOffset,
                  upright: heading,
                ),
                _dialMarker(
                  qibla,
                  Transform.rotate(
                    angle: _qiblaIconRotation * math.pi / 180,
                    child: SvgPicture.asset(
                      'assets/icons/qibla.svg',
                      width: 44 * s,
                      height: 44 * s,
                      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                    ),
                  ),
                  radius: _qiblaRadius,
                  offset: _qiblaOffset,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _directionLetter(String letter, double s) {
    return Text(
      letter,
      style: TextStyle(
        fontSize: 20 * s,
        fontWeight: FontWeight.bold,
        color: _brown,
        fontFamily: 'Inter',
      ),
    );
  }

  // Places a widget on the dial's edge at the given bearing (0 = top of dial)
  Widget _dialMarker(
    double bearingDeg,
    Widget child, {
    double radius = 1.0,
    Offset offset = Offset.zero,
    double upright = 0,
  }) {
    final a = bearingDeg * math.pi / 180;
    return Align(
      alignment: Alignment(radius * math.sin(a), -radius * math.cos(a)),
      child: Transform.translate(
        offset: offset,
        child: Transform.rotate(
          angle: upright * math.pi / 180, // pass the heading to keep it upright
          child: child,
        ),
      ),
    );
  }
}


/// Outer ring plus the tick marks around the dial.
class _DialPainter extends CustomPainter {
  const _DialPainter({required this.color, required this.scale});

  final Color color;
  final double scale;

  // How many short filler ticks sit between each N/NE/E/... tick.
  // 5 = a filler every 7.5 degrees. Lower = fewer ticks, higher = more.
  static const int _fillersPerSegment = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;

    // outer ring
    final ringWidth = math.max(3.0, 4 * scale);
    canvas.drawCircle(
      center,
      radius - ringWidth / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringWidth
        ..color = color,
    );

    // 8 segments of 45 degrees (N, NE, E, SE, S, SW, W, NW)
    const perSegment = _fillersPerSegment + 1;
    const tickCount = 8 * perSegment;
    const stepDeg = 360 / tickCount;
    final outer = radius - ringWidth - 5 * scale;

    for (var i = 0; i < tickCount; i++) {
      final isDirection = i % perSegment == 0; // N, NE, E, ...
      final isCardinal = isDirection && (i ~/ perSegment) % 2 == 0; // N, E, S, W

      final double length;
      final double width;
      final double alpha;

      if (isCardinal) {
        length = 20 * scale;
        width = math.max(1.5, 2.6 * scale);
        alpha = 1.0;
      } else if (isDirection) {
        length = 14 * scale;
        width = math.max(1.2, 2.0 * scale);
        alpha = 0.85;
      } else {
        length = 7 * scale;
        width = math.max(1.0, 1.3 * scale);
        alpha = 0.5;
      }

      final angle = i * stepDeg * math.pi / 180;
      final dir = Offset(math.sin(angle), -math.cos(angle));

      canvas.drawLine(
        center + dir * outer,
        center + dir * (outer - length),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width
          ..color = color.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.color != color || old.scale != scale;
}

/// Sharp dart-shaped pointer that points down at the dial.
class _PointerPainter extends CustomPainter {
  const _PointerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height * 0.22) // notch in the back
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height) // sharp tip
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PointerPainter old) => old.color != color;
}