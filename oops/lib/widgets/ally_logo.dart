import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';

/// Ally mark — the original idea (an "A" crossed by a hand-saw) redrawn as a
/// clean vector: sharp geometric A, serrated blade, handle with a grip hole.
///
/// All geometry lives in a 100×100 box so it stays crisp at any size and can
/// take any colour set. Mirrors `admin/src/components/brand/AllyLogo.jsx`.
class _MarkPainter extends CustomPainter {
  final Color letter;
  final Color blade;
  final Color handle;

  /// Colour of the gap that separates the saw from the letter.
  final Color cutout;

  /// Blade travel along its own axis, in 100-box units (used by the loader).
  final double bladeShift;

  const _MarkPainter({
    required this.letter,
    required this.blade,
    required this.handle,
    required this.cutout,
    this.bladeShift = 0,
  });

  // Unit vector along the blade (rising to the right).
  static const double _dx = 0.9246, _dy = -0.3759;

  static Path _letterPath(double s) => Path()
    ..moveTo(12 * s, 94 * s)
    ..lineTo(41 * s, 10 * s)
    ..lineTo(59 * s, 10 * s)
    ..lineTo(88 * s, 94 * s)
    ..lineTo(69 * s, 94 * s)
    ..lineTo(50 * s, 36 * s)
    ..lineTo(31 * s, 94 * s)
    ..close();

  static Path _bladePath(double s) {
    const pts = <List<double>>[
      [30, 60], [94, 34], [94, 48], // top edge, tip, tip underside
      [91.3, 56.66], [83.33, 52.33], [80.63, 60.99], [72.67, 56.67],
      [69.96, 65.32], [62, 61], [59.3, 69.66], [51.33, 65.33],
      [48.63, 73.99], [40.67, 69.67], [37.97, 78.32], [30, 74],
    ];
    final p = Path()..moveTo(pts[0][0] * s, pts[0][1] * s);
    for (final q in pts.skip(1)) {
      p.lineTo(q[0] * s, q[1] * s);
    }
    return p..close();
  }

  static Path _handlePath(double s) {
    final p = Path()
      ..moveTo(4 * s, 70.8 * s)
      ..lineTo(34 * s, 58.6 * s)
      ..lineTo(36 * s, 77 * s)
      ..lineTo(6 * s, 88.5 * s)
      ..close();
    // grip hole
    final hole = Path()
      ..addOval(Rect.fromCenter(
          center: Offset(20 * s, 73.8 * s), width: 8 * s, height: 13 * s));
    return Path.combine(PathOperation.difference, p, hole);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 100;
    canvas.save();
    canvas.translate(
      (size.width - 100 * s) / 2,
      (size.height - 100 * s) / 2,
    );

    // 1) the letter
    canvas.drawPath(_letterPath(s), Paint()..color = letter);

    // 2) the saw (blade + handle) slides along its axis, with a cut-out gap
    canvas.save();
    canvas.translate(_dx * bladeShift * s, _dy * bladeShift * s);
    final saw = Path()
      ..addPath(_bladePath(s), Offset.zero)
      ..addPath(_handlePath(s), Offset.zero);

    canvas.drawPath(
      saw,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 4.2 * s
        ..color = cutout,
    );
    canvas.drawPath(_bladePath(s), Paint()..color = blade);
    canvas.drawPath(_handlePath(s), Paint()..color = handle);
    // soften corners
    final soft = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.2 * s;
    canvas.drawPath(_bladePath(s), soft..color = blade);
    canvas.drawPath(_handlePath(s), soft..color = handle);
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkPainter o) =>
      o.letter != letter ||
      o.blade != blade ||
      o.handle != handle ||
      o.cutout != cutout ||
      o.bladeShift != bladeShift;
}

/// The bare mark. Defaults are tuned for use on a blue tile (white letter,
/// soft-white blade). Pass [AllyMark.onLight] colours for white backgrounds.
class AllyMark extends StatelessWidget {
  final double size;
  final Color letter;
  final Color blade;
  final Color handle;
  final Color cutout;

  const AllyMark({
    super.key,
    this.size = 32,
    this.letter = Colors.white,
    this.blade = const Color(0xFFCFE0FF),
    this.handle = Colors.white,
    this.cutout = AppColors.primary,
  });

  /// Brand colours on a white / light background (original-logo look).
  const AllyMark.onLight({super.key, this.size = 32})
      : letter = AppColors.primary,
        blade = AppColors.primaryBorder,
        handle = AppColors.primaryDeep,
        cutout = Colors.white;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MarkPainter(
        letter: letter,
        blade: blade,
        handle: handle,
        cutout: cutout,
      ),
    );
  }
}

/// App-icon style logo: rounded blue tile + mark. Optional wordmark.
class AllyLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;
  final Color? wordmarkColor;

  const AllyLogo({
    super.key,
    this.size = 56,
    this.showWordmark = false,
    this.wordmarkColor,
  });

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryLight, AppColors.primaryDark],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0x2E000000),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Center(
        child: AllyMark(
          size: size * 0.68,
          cutout: const Color(0xFF2A6CEB),
        ),
      ),
    );

    if (!showWordmark) return tile;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        tile,
        SizedBox(width: size * 0.26),
        Text(
          'Ally',
          style: TextStyle(
            fontSize: size * 0.62,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            height: 1,
            color: wordmarkColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// Sawdust + ground shadow drawn in the same 100×100 box as [_MarkPainter].
class _SawdustPainter extends CustomPainter {
  final double t; // 0..1 loop progress
  final double stroke; // -1 (pulled back) .. 1 (pushed through)
  final Color dust;

  /// false: ground shadow (drawn behind the mark); true: flakes (drawn on top).
  final bool flakes;

  const _SawdustPainter({required this.t, required this.stroke, required this.dust, required this.flakes});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 100;
    canvas.save();
    canvas.translate((size.width - 100 * s) / 2, (size.height - 100 * s) / 2);

    if (!flakes) {
      // Ground shadow: widens slightly as the saw pushes through.
      final shadowW = (58 + 6 * stroke) * s;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(50 * s, 99 * s), width: shadowW, height: 5 * s),
        Paint()..color = const Color(0x1A0B1B3F),
      );
      canvas.restore();
      return;
    }

    // Sawdust: small flakes falling from where the blade bites the letter.
    const count = 7;
    for (var i = 0; i < count; i++) {
      final p = (t * 1.6 + i / count) % 1.0; // each flake has its own phase
      final side = i.isEven ? -1.0 : 1.0;
      final drift = side * (3 + (i % 3) * 2.2) * p;
      final x = (61 + drift) * s;
      final y = (70 + 26 * p * p) * s; // gentle gravity
      final alpha = (1 - p) * 0.9;
      canvas.drawCircle(
        Offset(x, y),
        (1.0 + (i % 3) * 0.35) * s,
        Paint()..color = dust.withValues(alpha: alpha),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SawdustPainter o) => o.t != t || o.stroke != stroke;
}

/// Branded loader: the saw cuts through the "A" (fast push, slower pull),
/// sawdust falls from the cut and a soft shadow breathes underneath.
class AllyLoader extends StatefulWidget {
  final double size;
  final String? message;

  const AllyLoader({super.key, this.size = 56, this.message});

  @override
  State<AllyLoader> createState() => _AllyLoaderState();
}

class _AllyLoaderState extends State<AllyLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// -1..1 saw position: quick push (first 40% of the loop), slower pull back.
  static double _stroke(double t) {
    if (t < 0.4) return -1 + 2 * Curves.easeOutCubic.transform(t / 0.4);
    return 1 - 2 * Curves.easeInOutSine.transform((t - 0.4) / 0.6);
  }

  @override
  Widget build(BuildContext context) {
    final loader = AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final stroke = _stroke(_c.value);
        return SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(
            foregroundPainter: _SawdustPainter(
                t: _c.value, stroke: stroke, dust: AppColors.primaryLight, flakes: true),
            child: CustomPaint(
              painter: _SawdustPainter(
                  t: _c.value, stroke: stroke, dust: AppColors.primaryLight, flakes: false),
              foregroundPainter: _MarkPainter(
                letter: AppColors.primary,
                blade: AppColors.primaryBorder,
                handle: AppColors.primaryDeep,
                cutout: Colors.white,
                bladeShift: 8 * stroke,
              ),
            ),
          ),
        );
      },
    );

    if (widget.message == null) return loader;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        loader,
        const SizedBox(height: 16),
        Text(
          widget.message!,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
