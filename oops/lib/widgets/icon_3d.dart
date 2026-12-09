import 'package:flutter/material.dart';
import 'lucide_3d.dart';

/// Flat Lucide icon, keyed by name (e.g. `Icon3D('credit_card')`). Kept under
/// the old name so existing call sites keep working.
class Icon3D extends StatelessWidget {
  final String name;
  final double size;
  final double opacity;
  final Color? color;
  const Icon3D(this.name,
      {super.key, this.size = 24, this.opacity = 1, this.color});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Lucide3D(name, size: size, color: color),
    );
  }
}
