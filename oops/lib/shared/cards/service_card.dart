import '../../utils/extensions.dart';
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimensions.dart';
import '../../widgets/app_card.dart';
import '../utils/category_helper.dart';
import '../../l10n/app_translations.dart';
import '../../widgets/network_image_x.dart';

class ServiceCard extends StatelessWidget {
  final String title;
  final String category;
  final String price;
  final String? rating;
  final String? imageUrl;
  final String? duration;
  final String? shortDescription;
  final bool isFeatured;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;

  const ServiceCard({
    super.key,
    this.title = 'Deep House Cleaning',
    this.category = 'Cleaning',
    this.price = '₹1,499',
    this.rating,
    this.imageUrl,
    this.duration,
    this.shortDescription,
    this.isFeatured = false,
    this.icon,
    this.iconColor,
    this.onTap,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final effectiveImageUrl = (imageUrl != null && imageUrl!.isNotEmpty)
        ? imageUrl!
        : CategoryHelper.getServiceImageUrl('', category, title);
    final effectiveIcon = icon ?? CategoryHelper.getCategoryIcon(category);
    final effectiveIconColor = iconColor ?? CategoryHelper.getCategoryColor(category);

    return AppCard(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.md),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(color: theme.dividerColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                  child: effectiveImageUrl.isNotEmpty
                      ? NetworkImageX(
                          effectiveImageUrl,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            width: 64,
                            height: 64,
                            color: effectiveIconColor.withValues(alpha: 0.1),
                            child: Icon(effectiveIcon, color: effectiveIconColor, size: 28),
                          ),
                        )
                      : Container(
                          width: 64,
                          height: 64,
                          color: effectiveIconColor.withValues(alpha: 0.1),
                          child: Icon(effectiveIcon, color: effectiveIconColor, size: 28),
                        ),
                ),
                if (isFeatured)
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.warning,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(AppDimensions.radiusMd),
                          bottomRight: Radius.circular(AppDimensions.radiusSm),
                        ),
                      ),
                      child: Text('text'.tr(context),
                        style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: AppDimensions.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          category.humanized,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: effectiveIconColor,
                            letterSpacing: 0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isFeatured) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.warningSurface,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('featured'.tr(context),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: AppColors.warningDark,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (shortDescription != null && shortDescription!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      shortDescription!,
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            if (rating != null && rating!.isNotEmpty) ...[
                              const Icon(Icons.star_rounded, color: AppColors.starRating, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                rating!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                            if (duration != null && duration!.isNotEmpty) ...[
                              if (rating != null && rating!.isNotEmpty)
                                const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  rating != null && rating!.isNotEmpty
                                      ? '• $duration'
                                      : duration!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        price,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (onAdd != null) ...[
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: onAdd,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  minimumSize: const Size(64, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                  ),
                ),
                child: Text('add'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
