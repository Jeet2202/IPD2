// File: lib/worker/marketplace/widgets/marketplace_booking_card.dart

import '../../../utils/extensions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../../models/marketplace_booking_model.dart';
import '../../../../l10n/app_translations.dart';

class MarketplaceBookingCard extends StatelessWidget {
  final MarketplaceBookingItem booking;
  final VoidCallback onTap;

  const MarketplaceBookingCard({
    super.key,
    required this.booking,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isInspection = booking.isInspection || booking.bookingType == 'inspection_request';
    final isCustom = booking.bookingType == 'custom_service';
    final primaryColor = isInspection
        ? AppColors.violet500
        : isCustom
            ? AppColors.warningDark
            : AppColors.primary;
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
            // Top Row: Category Badge, Recommended Badge, & Booking Number
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isInspection
                                  ? LucideIcons.clipboardCheck
                                  : isCustom
                                      ? LucideIcons.squarePen
                                      : LucideIcons.wrench,
                              size: 14,
                              color: primaryColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isInspection
                                  ? 'inspection_visit'.tr(context)
                                  : isCustom
                                      ? 'custom_service_request'.tr(context)
                                      : 'standard'.tr(context),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (booking.hasApplied)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.emerald50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.emerald200),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(LucideIcons.circleCheck, size: 13, color: AppColors.successDark),
                              const SizedBox(width: 3),
                              Text(
                                'applied'.tr(context),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.emerald700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (booking.isRecommended)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.warningSurface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.amber200),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, size: 13, color: AppColors.warningDark),
                              const SizedBox(width: 3),
                              Text(
                                'recommended'.tr(context),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.amber700,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  booking.bookingNumber,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate500,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Service Name
            Text(
              AppTranslations.getLocalizedName(context, booking.serviceName),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.slate900,
                letterSpacing: -0.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 10),

            // Location & Distance Row
            Row(
              children: [
                const Icon(LucideIcons.mapPin, size: 16, color: AppColors.slate500),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    booking.address.approximateLocation,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.slate100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    distanceText,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate500,
                    ),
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
                    const Icon(LucideIcons.calendar, size: 14, color: AppColors.slate500),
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
                      const Icon(LucideIcons.clock, size: 14, color: AppColors.slate500),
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

            if (booking.problemDescription != null && booking.problemDescription!.isNotEmpty) ...[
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
                  style: const TextStyle(fontSize: 12, color: AppColors.slate600, height: 1.3),
                ),
              ),
            ],

            if (booking.problemPhotos.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    const Icon(LucideIcons.images, size: 14, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      '${booking.problemPhotos.length} ${'attached_photos'.tr(context)}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
            ],

            const Divider(height: 1, color: AppColors.slate100),

            const SizedBox(height: 12),

            // Bottom Row: Price & View Details CTA
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'estimated_price'.tr(context),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slate500,
                      ),
                    ),
                    Text(
                      formattedPrice,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: isInspection ? AppColors.violet600 : AppColors.successDark,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'view_details'.tr(context),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(LucideIcons.chevronRight, size: 12, color: AppColors.primary),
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
