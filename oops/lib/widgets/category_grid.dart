import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/theme/app_colors.dart';
import '../l10n/app_translations.dart';
import '../models/category_model.dart';
import '../shared/utils/category_helper.dart';
import 'lucide_3d.dart';
import 'network_image_x.dart';

/// Category grid used on Home and on the "All categories" screen.
///
/// Rows are laid out one by one, so each row is only as tall as its longest
/// label: a row of one-line names ("Cleaning", "Painting") no longer reserves
/// room for three lines. Tiles stay square and line up in every row.
///
/// When [maxItems] is set and there are more categories than fit, the last
/// slot becomes a "View all" tile showing how many more there are. Home only
/// receives the first few categories, so it passes [totalCount] (from
/// /categories); without it, a full first page is treated as "maybe more"
/// and the tile shows no number.
class CategoryGrid extends StatelessWidget {
  final List<CategoryModel> categories;
  final int columns;
  final int? maxItems;
  final ValueChanged<CategoryModel> onTap;
  final VoidCallback? onViewAll;
  final double gap;
  final double rowGap;
  final int? totalCount;

  const CategoryGrid({
    super.key,
    required this.categories,
    required this.onTap,
    this.columns = 4,
    this.maxItems,
    this.onViewAll,
    this.gap = 10,
    this.rowGap = 16,
    this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    final limit = maxItems;
    final total = totalCount;
    final overflow =
        limit != null &&
        onViewAll != null &&
        (total != null ? total > limit : categories.length >= limit);
    final shown = overflow
        ? categories.take(limit - 1).toList()
        : (limit != null ? categories.take(limit).toList() : categories);

    final cells = <Widget>[
      for (final c in shown) CategoryTile(category: c, onTap: () => onTap(c)),
      if (overflow)
        ViewAllCategoryTile(
          moreCount: total != null ? total - shown.length : null,
          onTap: onViewAll!,
        ),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += columns) {
      final chunk = cells.sublist(i, (i + columns).clamp(0, cells.length));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var j = 0; j < columns; j++) ...[
              if (j > 0) SizedBox(width: gap),
              Expanded(
                child: j < chunk.length ? chunk[j] : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
      if (i + columns < cells.length) rows.add(SizedBox(height: rowGap));
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

/// One square art tile with the category name under it (up to 3 lines, so
/// long names such as "General Home Services" or Hindi names are never cut).
class CategoryTile extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;

  const CategoryTile({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cat = category;
    final name = AppTranslations.getLocalizedName(context, cat.name);
    // An image uploaded by an admin wins; otherwise 3D art (generic fallback).
    final art = cat.image.isNotEmpty
        ? null
        : (CategoryHelper.getCategory3dAsset(
                cat.slug.isNotEmpty ? cat.slug : cat.name,
              ) ??
              'assets/icons/fluent/toolbox.png');

    return Semantics(
      button: true,
      label: name,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(
                builder: (context, box) {
                  return Container(
                    decoration: BoxDecoration(
                      // One calm colour for every tile; the icon carries the accent.
                      color: art != null ? AppColors.slate100 : AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: art != null
                          ? null
                          : Border.all(color: AppColors.divider),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: art != null
                        ? Stack(
                            alignment: Alignment.center,
                            children: [
                              Padding(
                                padding: EdgeInsets.all(box.maxWidth * 0.24),
                                child: Lucide3D(
                                  art.split('/').last.replaceAll('.png', ''),
                                  color: AppColors.slate700,
                                ),
                              ),
                              if (cat.etaMinutes != null)
                                Positioned(
                                  bottom: 6,
                                  child: _EtaChip(minutes: cat.etaMinutes!),
                                ),
                            ],
                          )
                        : NetworkImageX(
                            cat.resolvedImage,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              cat.resolvedIcon,
                              color: cat.resolvedColor,
                              size: 28,
                            ),
                          ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: AppColors.slate700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Last slot of a capped grid: "+3" on the tile, "View all" under it.
class ViewAllCategoryTile extends StatelessWidget {
  final int? moreCount;
  final VoidCallback onTap;

  const ViewAllCategoryTile({
    super.key,
    required this.moreCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final label = 'view_all'.tr(context);
    return Semantics(
      button: true,
      label: moreCount != null ? '$label, +$moreCount' : label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.slate100,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      LucideIcons.layoutGrid,
                      size: 22,
                      color: AppColors.primary,
                    ),
                    if (moreCount != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '+$moreCount',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EtaChip extends StatelessWidget {
  final int minutes;
  const _EtaChip({required this.minutes});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.divider),
      ),
      child: Text(
        '$minutes ${'mins_short'.tr(context)}',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.secondaryDark,
        ),
      ),
    );
  }
}
