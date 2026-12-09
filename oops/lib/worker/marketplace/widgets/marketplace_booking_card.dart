import 'package:oops/widgets/lucide_3d.dart';
// File: lib/worker/marketplace/widgets/marketplace_booking_card.dart

import '../../../shared/utils/price_text.dart';
import '../../../utils/extensions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/utils/category_helper.dart';
import '../../../widgets/network_image_x.dart';
import 'package:flutter/material.dart';
import '../../../../models/marketplace_booking_model.dart';
import '../../../../l10n/app_translations.dart';

class MarketplaceBookingCard extends StatelessWidget {
  final MarketplaceBookingItem booking;
  final VoidCallback onTap;

  /// Position in the list; spreads the fallback photos so neighbours differ.
  final int variant;

  const MarketplaceBookingCard({
    super.key,
    required this.booking,
    required this.onTap,
    this.variant = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isInspection =
        booking.isInspection || booking.bookingType == 'inspection_request';
    final isCustom = booking.bookingType == 'custom_service';
    final primaryColor = isInspection
        ? AppColors.violet500
        : isCustom
        ? AppColors.warningDark
        : AppColors.successDark;
    final formattedPrice = booking.estimatedPrice != null
        ? '₹ ${booking.estimatedPrice!.toStringAsFixed(0)}'
        : '₹ ${booking.baseMarketPrice.toStringAsFixed(0)}';

    final distanceText = booking.distanceKm != null
        ? '${booking.distanceKm!.toStringAsFixed(1)} ${'km_away'.tr(context)}'
        : 'location_available'.tr(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.slate200, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Only the states that change what the worker should do get a marker.
            if (booking.hasApplied || booking.isRecommended || isInspection)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    if (booking.hasApplied) ...[
                      const Icon(
                        LucideIcons.circleCheck,
                        size: 20,
                        color: AppColors.successDark,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'applied'.tr(context),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.successDark,
                        ),
                      ),
                      const SizedBox(width: 14),
                    ],
                    if (booking.isRecommended) ...[
                      const Icon(
                        Icons.star_rounded,
                        size: 22,
                        color: AppColors.warningDark,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'recommended'.tr(context),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.warningDark,
                        ),
                      ),
                      const SizedBox(width: 14),
                    ],
                    if (isInspection) ...[
                      Icon(
                        LucideIcons.clipboardCheck,
                        size: 20,
                        color: primaryColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'inspection_visit'.tr(context),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

            // Job identity: big 3D picture of the trade + name + distance, so
            // the job type can be recognised without reading.
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Photo of the actual job (falls back to the 3D trade icon), so the
                // worker can tell a fan repair from a tap repair at a glance.
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: NetworkImageX(
                      CategoryHelper.getVariedServiceImageUrl(
                        '',
                        booking.categorySlug,
                        booking.serviceName,
                        variant: variant,
                      ),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.slate100,
                        padding: const EdgeInsets.all(12),
                        child: Lucide3D.asset(
                          CategoryHelper.getCategory3dAsset(
                                booking.categorySlug.isNotEmpty
                                    ? booking.categorySlug
                                    : booking.serviceName,
                              ) ??
                              'assets/icons/doodle/toolbox.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppTranslations.getLocalizedName(
                          context,
                          booking.serviceName,
                        ),
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate900,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Lucide3D.asset(
                            'assets/icons/doodle/round_pushpin.png',
                            width: 18,
                            height: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              distanceText,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.slate700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Area name (kept, smaller)
            Row(
              children: [
                const Icon(
                  LucideIcons.navigation,
                  size: 14,
                  color: AppColors.slate500,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    booking.address.approximateLocation,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Scheduled Date & Time Row
            if (booking.scheduledDate != null || booking.scheduledTime != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Lucide3D.asset(
                      'assets/icons/doodle/spiral_calendar.png',
                      width: 16,
                      height: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      booking.scheduledDate?.prettyDate ?? 'ASAP',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slate600,
                      ),
                    ),
                    if (booking.scheduledTime != null) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        LucideIcons.clock,
                        size: 14,
                        color: AppColors.slate500,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        booking.scheduledTime!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.slate600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

            if (booking.problemDescription != null &&
                booking.problemDescription!.isNotEmpty) ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Text(
                  booking.problemDescription!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.slate600,
                    height: 1.3,
                  ),
                ),
              ),
            ],

            if (booking.problemPhotos.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    const Icon(
                      LucideIcons.images,
                      size: 14,
                      color: AppColors.successDark,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${booking.problemPhotos.length} ${'attached_photos'.tr(context)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.successDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const Divider(height: 1, color: AppColors.slate100),

            const SizedBox(height: 12),

            // Big price, then one big green button
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color:
                        (isInspection
                                ? AppColors.violet600
                                : AppColors.successDark)
                            .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: PriceText.isZeroPrice(formattedPrice)
                      // No price yet (quote still to be given): say so instead of "₹ 0".
                      ? Text(
                          'quote_pending'.tr(context),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isInspection
                                ? AppColors.violet600
                                : AppColors.successDark,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.indianRupee,
                              size: 16,
                              color: isInspection
                                  ? AppColors.violet600
                                  : AppColors.successDark,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              formattedPrice.replaceAll('₹', '').trim(),
                              style: TextStyle(
                                fontSize: 20,
                                height: 1.0,
                                fontWeight: FontWeight.w800,
                                color: isInspection
                                    ? AppColors.violet600
                                    : AppColors.successDark,
                              ),
                            ),
                          ],
                        ),
                ),
                const Spacer(),
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.successDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'view_details'.tr(context),
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        LucideIcons.arrowRight,
                        size: 15,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
