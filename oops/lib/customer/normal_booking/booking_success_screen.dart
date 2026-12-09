// File: lib/customer/normal_booking/booking_success_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_dimensions.dart';
import '../../models/booking_model.dart';
import '../../l10n/app_translations.dart';

class BookingSuccessScreen extends StatelessWidget {
  final BookingModel? booking;

  const BookingSuccessScreen({
    super.key,
    this.booking,
  });

  @override
  Widget build(BuildContext context) {
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    BookingModel? b = booking;
    if (routeArgs is Map<String, dynamic> && routeArgs['booking'] is BookingModel) {
      b = routeArgs['booking'] as BookingModel;
    }

    final bookingNumber = b?.bookingNumber ?? 'KS202600001';
    final serviceName = b?.serviceSnapshot.name ?? 'Home Service';
    final addressLine = b?.addressSnapshot.shortAddress ?? 'Service Location';
    final scheduledDate = b?.scheduledDate ?? 'Today';
    final scheduledTime = b?.scheduledTime ?? 'Flexible';
    final status = (b?.status ?? 'pending').toUpperCase();

    return Scaffold(      appBar: AppBar(
        automaticallyImplyLeading: false,        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(LucideIcons.x),
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.customerHome,
              (route) => false,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        child: Column(
          children: [
            SizedBox(height: 20),

            // Success Green Badge / Animation Placeholder
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.green100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.circleCheck,
                color: AppColors.green600,
                size: 56,
              ),
            ),

            SizedBox(height: 20),

            Text('booking_successful'.tr(context),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 6),
            Text('your_booking_request_has_been'.tr(context),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13),
            ),

            SizedBox(height: 24),

            // Booking Number Badge
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.slate50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('booking_id_2'.tr(context), style: TextStyle(fontSize: 13)),
                  Text(
                    bookingNumber,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: bookingNumber));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('booking_id_copied_to_clipboard'.tr(context))),
                      );
                    },
                    child: Icon(LucideIcons.copy, size: 16, color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),

            SizedBox(height: 28),

            // Booking Summary Details Card
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.divider),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildDetailRow(
                    icon: LucideIcons.wrench,
                    label: 'Service',
                    value: serviceName,
                  ),
                  Divider(height: 20, color: AppColors.divider),
                  _buildDetailRow(
                    icon: LucideIcons.mapPin,
                    label: 'Address',
                    value: addressLine,
                    stacked: true,
                  ),
                  Divider(height: 20, color: AppColors.divider),
                  _buildDetailRow(
                    icon: LucideIcons.calendarDays,
                    label: 'Scheduled Date',
                    value: scheduledDate,
                  ),
                  Divider(height: 20, color: AppColors.divider),
                  _buildDetailRow(
                    icon: LucideIcons.clock,
                    label: 'Scheduled Time',
                    value: scheduledTime,
                  ),
                  Divider(height: 20, color: AppColors.divider),
                  _buildDetailRow(
                    icon: LucideIcons.info,
                    label: 'Status',
                    valueWidget: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.warningSurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.warningDark),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 36),

            // Navigation Buttons
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.customerBookings);
                },
                icon: Icon(Icons.list_alt_rounded),
                label: Text('view_my_bookings'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
                ),
              ),
            ),

            SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.customerHome,
                    (route) => false,
                  );
                },
                icon: Icon(LucideIcons.house),
                label: Text('back_to_home'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Theme.of(context).dividerColor),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusMd)),
                ),
              ),
            ),

            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    String? value,
    Widget? valueWidget,
    bool stacked = false,
  }) {
    if (stacked) {
      // Long text (address): label on top, value below on full width.
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textPrimary),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 13)),
                SizedBox(height: 4),
                Text(
                  value ?? '',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textPrimary),
        SizedBox(width: 10),
        Text(label, style: TextStyle(fontSize: 13)),
        if (valueWidget != null) ...[
          Spacer(),
          valueWidget,
        ] else
          Expanded(
            child: Text(
              value ?? '',
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
      ],
    );
  }
}
