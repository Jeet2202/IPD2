import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';

/// "Finding someone near you" loader: a location pin drops onto a small map
/// disc and bounces, while a ring ripples outward from where it lands.
///
/// [compact] draws only the pin and ripple (for inline banners, ~20–28 px).
/// Pure Flutter animation, no assets or packages.
class NearbySearchLoader extends StatefulWidget {
  final double size;
  final bool compact;
  final Color color;

  const NearbySearchLoader({
    super.key,
    this.size = 180,
    this.compact = false,
    this.color = AppColors.primary,
  });

  @override
  State<NearbySearchLoader> createState() => _NearbySearchLoaderState();
}

class _NearbySearchLoaderState extends State<NearbySearchLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          size: Size.square(widget.size),
          painter: _NearbyPainter(
            t: _c.value,
            compact: widget.compact,
            color: widget.color,
          ),
        ),
      ),
    );
  }
}

class _NearbyPainter extends CustomPainter {
  final double t;
  final bool compact;
  final Color color;

  const _NearbyPainter({required this.t, required this.compact, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final cx = w / 2;
    // Ground plane (an ellipse seen at an angle).
    final groundY = compact ? h * 0.80 : h * 0.70;
    final discW = compact ? w * 0.90 : w * 0.86;
    final discH = discW * 0.38;
    final disc = Rect.fromCenter(center: Offset(cx, groundY), width: discW, height: discH);

    if (!compact) {
      canvas.drawOval(disc, Paint()..color = AppColors.slate100);
      // Faint streets, clipped to the disc.
      canvas.save();
      canvas.clipPath(Path()..addOval(disc));
      final street = Paint()
        ..color = AppColors.slate300.withValues(alpha: 0.7)
        ..strokeWidth = w * 0.012
        ..style = PaintingStyle.stroke;
      canvas.drawLine(disc.topLeft + Offset(0, discH * 0.62), disc.topRight + Offset(0, discH * 0.18), street);
      canvas.drawLine(disc.topLeft + Offset(discW * 0.05, discH * 0.95), disc.topRight + Offset(-discW * 0.2, 0), street);
      canvas.drawLine(Offset(cx + discW * 0.08, disc.top), Offset(cx - discW * 0.06, disc.bottom), street);
      // A few blocks.
      final block = Paint()..color = AppColors.slate200;
      for (final o in const [Offset(-0.30, 0.30), Offset(0.22, 0.55), Offset(-0.12, 0.72), Offset(0.32, 0.25)]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx + o.dx * discW, disc.top + o.dy * discH),
              width: discW * 0.08,
              height: discH * 0.12,
            ),
            Radius.circular(w * 0.01),
          ),
          block,
        );
      }
      canvas.restore();
    }

    // Pin drop: falls during the first 45% of the loop, bounces, then rests.
    const dropEnd = 0.45;
    final dropT = (t / dropEnd).clamp(0.0, 1.0);
    final lift = (1 - Curves.bounceOut.transform(dropT)) * h * (compact ? 0.35 : 0.42);
    final landed = t >= dropEnd * 0.55;

    // Ripples from the landing point once the pin is down.
    if (landed) {
      for (var i = 0; i < 2; i++) {
        final rp = ((t - dropEnd * 0.55) / (1 - dropEnd * 0.55) + i * 0.5) % 1.0;
        final rw = discW * (0.15 + 0.85 * rp);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, groundY), width: rw, height: rw * 0.38),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * (compact ? 0.05 : 0.012)
            ..color = color.withValues(alpha: 0.45 * (1 - rp)),
        );
      }
    }

    // Shadow under the pin: smaller and lighter while it is in the air.
    final lift01 = (lift / (h * 0.42)).clamp(0.0, 1.0);
    final shadowW = w * (compact ? 0.32 : 0.16) * (1 - 0.5 * lift01);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, groundY), width: shadowW, height: shadowW * 0.35),
      Paint()..color = const Color(0xFF0B1B3F).withValues(alpha: 0.18 * (1 - 0.6 * lift01)),
    );

    // The pin itself (teardrop with a hole), tip touching the ground.
    final r = w * (compact ? 0.22 : 0.10);
    final tip = Offset(cx, groundY - lift);
    final head = Offset(cx, tip.dy - r * 2.1);
    final pin = Path()
      ..moveTo(tip.dx, tip.dy)
      ..cubicTo(tip.dx - r * 0.35, tip.dy - r * 0.8, head.dx - r, head.dy + r * 0.75, head.dx - r, head.dy)
      ..arcToPoint(Offset(head.dx + r, head.dy), radius: Radius.circular(r))
      ..cubicTo(head.dx + r, head.dy + r * 0.75, tip.dx + r * 0.35, tip.dy - r * 0.8, tip.dx, tip.dy)
      ..close();
    canvas.drawPath(pin, Paint()..color = color);
    canvas.drawCircle(head, r * 0.38, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_NearbyPainter o) => o.t != t || o.compact != compact || o.color != color;
}
