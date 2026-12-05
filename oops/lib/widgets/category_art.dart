import 'package:flutter/material.dart';

import '../shared/utils/category_helper.dart';

/// Designed stand-in for a service/category photo: soft tinted tile, a large
/// category glyph and a faint ring. Used whenever the backend has no real
/// image — no stock photos, no network, identical look on every device.
class CategoryArt extends StatelessWidget {
  final String slugOrName;
  final double? iconSize;

  const CategoryArt({super.key, required this.slugOrName, this.iconSize});

  @override
  Widget build(BuildContext context) {
    final color = CategoryHelper.getCategoryColor(slugOrName);
    final bg = CategoryHelper.getCategoryBgLight(slugOrName);
    final icon = CategoryHelper.getCategoryIcon(slugOrName);

    return LayoutBuilder(builder: (context, c) {
      final side = c.hasBoundedWidth && c.hasBoundedHeight
          ? (c.maxWidth < c.maxHeight ? c.maxWidth : c.maxHeight)
          : 80.0;
      final glyph = iconSize ?? side * 0.36;
      return ColoredBox(
        color: bg,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              right: -side * 0.18,
              bottom: -side * 0.18,
              child: Container(
                width: side * 0.78,
                height: side * 0.78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.08),
                ),
              ),
            ),
            Icon(icon, size: glyph, color: color),
          ],
        ),
      );
    });
  }
}
