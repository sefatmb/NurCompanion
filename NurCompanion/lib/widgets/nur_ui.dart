import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';

/// Shared pieces of the app's look. Every page builds its headers, cards,
/// icon circles and tiles from these, so all pages match.

/// Soft shadow under every white card.
List<BoxShadow> get kCardShadow => [
      BoxShadow(
        color: const Color(0xFF0E7268).withValues(alpha: 0.08),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ];

/// The teal gradient used by every coloured header.
const LinearGradient kHeaderGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF1BA898), AppColors.primary, AppColors.primaryDark],
  stops: [0, 0.55, 1],
);

/// An SVG icon tinted one colour.
class NurIcon extends StatelessWidget {
  const NurIcon(this.asset, {super.key, this.size = 24, this.color = AppColors.primary});

  final String asset;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

/// White rounded card with the shared shadow. Tappable when [onTap] is set.
class NurCard extends StatelessWidget {
  const NurCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.color = Colors.white,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(kCardRadius);
    return Container(
      margin: margin,
      decoration: BoxDecoration(color: color, borderRadius: radius, boxShadow: kCardShadow),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Light teal rounded square with a teal icon, used at the start of rows.
class NurIconBadge extends StatelessWidget {
  const NurIconBadge({super.key, this.asset, this.icon, this.size = 46})
      : assert(asset != null || icon != null);

  final String? asset;
  final IconData? icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final iconSize = size * 0.52;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: asset != null
          ? NurIcon(asset!, size: iconSize)
          : Icon(icon, size: iconSize, color: AppColors.primary),
    );
  }
}

/// Small bold heading above a group of cards, with an optional action
/// on the right (for example "See all").
class NurSectionTitle extends StatelessWidget {
  const NurSectionTitle(this.text, {super.key, this.trailing, this.padding});

  final String text;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Solid teal rounded square with a white icon and a label under it,
/// used by the "All Features" grid on Home.
class NurFeatureTile extends StatelessWidget {
  const NurFeatureTile({
    super.key,
    required this.label,
    required this.asset,
    required this.onTap,
    this.scale = 1,
  });

  final String label;
  final String asset;
  final VoidCallback onTap;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final box = 58.0 * scale;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: box,
              height: box,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1BA898), AppColors.primaryDark],
                ),
                borderRadius: BorderRadius.circular(18 * scale),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: NurIcon(asset, size: 28 * scale, color: Colors.white),
            ),
            SizedBox(height: 8 * scale),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5 * scale,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: AppColors.textSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Teal gradient box with stars and a mosque skyline along the bottom.
/// Used by the Home header, the splash screen and the Qibla page.
class NurHeaderBackground extends StatelessWidget {
  const NurHeaderBackground({
    super.key,
    required this.child,
    this.borderRadius,
    this.skylineHeight = 70,
    this.padding = EdgeInsets.zero,
    this.showMoon = false,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final double skylineHeight;
  final EdgeInsetsGeometry padding;

  /// A small crescent; only on big headers (Home, splash) where it has room.
  final bool showMoon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: kHeaderGradient, borderRadius: borderRadius),
      clipBehavior: borderRadius == null ? Clip.none : Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _StarsPainter(showMoon: showMoon))),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: skylineHeight,
            child: const CustomPaint(painter: MosqueSkylinePainter()),
          ),
          SizedBox(
            width: double.infinity,
            child: Padding(padding: padding, child: child),
          ),
        ],
      ),
    );
  }
}

/// A few small faint stars scattered over a header.
class _StarsPainter extends CustomPainter {
  const _StarsPainter({required this.showMoon});

  final bool showMoon;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.22);
    // Fixed positions (fractions of the box) so the stars never jump around.
    const stars = [
      (0.08, 0.12, 1.6), (0.22, 0.30, 1.0), (0.37, 0.08, 1.3), (0.55, 0.22, 0.9),
      (0.68, 0.10, 1.5), (0.83, 0.28, 1.1), (0.93, 0.07, 1.0), (0.15, 0.48, 0.8),
      (0.76, 0.46, 0.9), (0.46, 0.40, 0.7),
    ];
    for (final (x, y, r) in stars) {
      canvas.drawCircle(Offset(size.width * x, size.height * y), r * 1.4, paint);
    }
    if (!showMoon) return;
    // A thin crescent to the left of the clock.
    final c = Offset(size.width * 0.09, size.height * 0.42);
    final moon = Path()
      ..addOval(Rect.fromCircle(center: c, radius: 9))
      ..fillType = PathFillType.evenOdd;
    final cut = Path()..addOval(Rect.fromCircle(center: c.translate(4, -3), radius: 8));
    canvas.drawPath(
      Path.combine(PathOperation.difference, moon, cut),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _StarsPainter oldDelegate) =>
      oldDelegate.showMoon != showMoon;
}

/// An original silhouette of domes and minarets, drawn in soft white.
/// It scales to whatever box it is given.
class MosqueSkylinePainter extends CustomPainter {
  const MosqueSkylinePainter({this.color});

  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final back = Paint()..color = (color ?? Colors.white).withValues(alpha: 0.08);
    final front = Paint()..color = (color ?? Colors.white).withValues(alpha: 0.14);

    // Back row: low wide domes across the whole width.
    final backPath = Path()..moveTo(0, h);
    backPath.lineTo(0, h * 0.62);
    for (final (cx, r) in [(0.12, 0.10), (0.40, 0.08), (0.62, 0.09), (0.90, 0.11)]) {
      _dome(backPath, w * cx, h * 0.62, w * r, h * 0.30);
    }
    backPath
      ..lineTo(w, h * 0.62)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(backPath, back);

    // Front: a central mosque with a big dome, two small domes and minarets.
    final base = h * 0.78;
    final p = Path()..moveTo(0, h);
    p.lineTo(0, base);
    _minaret(p, w * 0.20, base, w * 0.022, h * 0.62);
    _dome(p, w * 0.36, base, w * 0.06, h * 0.22);
    p.lineTo(w * 0.42, base);
    p.lineTo(w * 0.42, h * 0.56);
    _dome(p, w * 0.50, h * 0.56, w * 0.08, h * 0.36);
    p.lineTo(w * 0.58, h * 0.56);
    p.lineTo(w * 0.58, base);
    _dome(p, w * 0.64, base, w * 0.06, h * 0.22);
    _minaret(p, w * 0.80, base, w * 0.022, h * 0.62);
    p
      ..lineTo(w, base)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(p, front);
  }

  /// Onion dome from (cx - r) to (cx + r) on [baseY], [height] tall.
  void _dome(Path p, double cx, double baseY, double r, double height) {
    p.lineTo(cx - r, baseY);
    p.cubicTo(cx - r, baseY - height * 0.55, cx - r * 0.35, baseY - height * 0.7, cx,
        baseY - height);
    p.cubicTo(cx + r * 0.35, baseY - height * 0.7, cx + r, baseY - height * 0.55, cx + r,
        baseY);
  }

  /// Thin tower with a pointed cap.
  void _minaret(Path p, double cx, double baseY, double halfW, double height) {
    final top = baseY - height;
    p.lineTo(cx - halfW, baseY);
    p.lineTo(cx - halfW, top + height * 0.18);
    p.lineTo(cx - halfW * 1.5, top + height * 0.16);
    p.lineTo(cx - halfW * 1.5, top + height * 0.12);
    p.lineTo(cx, top - math.max(4, height * 0.08));
    p.lineTo(cx + halfW * 1.5, top + height * 0.12);
    p.lineTo(cx + halfW * 1.5, top + height * 0.16);
    p.lineTo(cx + halfW, top + height * 0.18);
    p.lineTo(cx + halfW, baseY);
  }

  @override
  bool shouldRepaint(covariant MosqueSkylinePainter oldDelegate) => oldDelegate.color != color;
}

/// Little grey bar at the top of a sheet.
class NurSheetHandle extends StatelessWidget {
  const NurSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: const Color(0x22000000),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

/// Eight-pointed star with a number in the middle, used for ayah numbers
/// and other counters.
class NurNumberMedallion extends StatelessWidget {
  const NurNumberMedallion(this.number, {super.key, this.size = 36, this.filled = false});

  final int number;
  final double size;

  /// Solid teal with white text instead of an outline.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StarPainter(filled: filled),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(size * 0.2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$number',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: size * 0.34,
                  fontWeight: FontWeight.w700,
                  color: filled ? Colors.white : AppColors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({required this.filled});

  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 * 0.86;
    Path square(double turn) {
      final p = Path();
      for (var i = 0; i < 4; i++) {
        final a = turn + i * math.pi / 2;
        final pt = c + Offset(math.cos(a), math.sin(a)) * r;
        i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
      }
      return p..close();
    }

    final star = Path.combine(PathOperation.union, square(0), square(math.pi / 4));
    if (filled) {
      canvas.drawPath(star, Paint()..color = AppColors.primary);
    } else {
      canvas.drawPath(star, Paint()..color = AppColors.primaryLight);
      canvas.drawPath(
        star,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = AppColors.primary,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) => oldDelegate.filled != filled;
}
