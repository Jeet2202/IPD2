import 'package:flutter/material.dart';

/// Full-colour 3D icon (Microsoft Fluent Emoji, MIT, see assets/icons/fluent/LICENSE).
/// Use instead of a line icon where a friendly, realistic look helps.
/// Pass the file name without extension, e.g. `Icon3D('credit_card')`.
class Icon3D extends StatelessWidget {
  final String name;
  final double size;
  final double opacity;
  const Icon3D(this.name, {super.key, this.size = 24, this.opacity = 1});

  @override
  Widget build(BuildContext context) {
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Opacity(
      opacity: opacity,
      child: Image.asset(
        'assets/icons/fluent/$name.png',
        width: size,
        height: size,
        cacheWidth: px,
        filterQuality: FilterQuality.medium,
        // A missing asset must never crash a screen.
        errorBuilder: (_, __, ___) => SizedBox(width: size, height: size),
      ),
    );
  }
}
