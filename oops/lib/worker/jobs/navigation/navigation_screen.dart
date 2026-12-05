// File: lib/worker/jobs/navigation/navigation_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../services/booking_chat_service.dart';
import '../../../widgets/booking_chat_bottom_sheet.dart';
import '../../../l10n/app_translations.dart';

class WorkerNavigationScreen extends StatelessWidget {
  const WorkerNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(      body: Stack(
        children: [
          // Full Screen Google Maps Placeholder
          Container(
            width: double.infinity,
            height: double.infinity,
            color: AppColors.slate200,
            child: Stack(
              children: [
                // Grid representation of roads/map
                GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                  ),
                  itemBuilder: (ctx, idx) => Container(
                    margin: EdgeInsets.all(1),
                    color: Colors.blueGrey.withOpacity(0.08),
                  ),
                ),

                // Curved Polyline representation
                Center(
                  child: Container(
                    width: 220,
                    height: 280,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.primary,
                        width: 5,
                      ),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),

                // Current Location Dot Marker
                Positioned(
                  bottom: 280,
                  left: 100,
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.primary,
                    child: Icon(LucideIcons.navigation,
                        color: Colors.white, size: 14),
                  ),
                ),

                // Destination Marker
                Positioned(
                  top: 240,
                  right: 110,
                  child: Column(
                    children: [
                      Icon(LucideIcons.mapPin,
                          color: AppColors.error, size: 36),
                      Text(
                        'mock_customer_name'.tr(context),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.slate900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Top Header & External Maps Floating Button
          SafeArea(
            child: Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(                    child: IconButton(
                      icon: Icon(LucideIcons.arrowLeft,
                          color: AppColors.slate900),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('opening_google_maps'.tr(context)),
                          backgroundColor: AppColors.slate900,
                        ),
                      );
                    },
                    icon: Icon(LucideIcons.externalLink, size: 16),
                    label: Text('open_google_maps'.tr(context)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.slate900,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ETA Floating Card Top Overlay
          Positioned(
            top: 90,
            left: 20,
            right: 20,
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.slate900,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.turn_right_rounded,
                        color: Colors.white, size: 24),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'mock_nav_direction'.tr(context),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'mock_nav_eta'.tr(context),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.slate400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Navigation & Customer Action Sheet
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 20,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Customer Header Row
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primaryTint,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            'mock_customer_initials'.tr(context),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'mock_customer_name'.tr(context),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.slate900,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'mock_nav_job_desc'.tr(context),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.slate500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(LucideIcons.phone,
                            color: AppColors.success),
                        onPressed: () async {
                          const phone = '+919876543210';
                          await Clipboard.setData(const ClipboardData(text: phone));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('copied_phone_to_clipboard'.tr(context)),
                                backgroundColor: AppColors.success,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                          final Uri launchUri = Uri(scheme: 'tel', path: phone);
                          if (await canLaunchUrl(launchUri)) {
                            await launchUrl(launchUri);
                          }
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.chat_bubble_outline_rounded,
                            color: AppColors.primary),
                        onPressed: () {
                          final chatService = BookingChatService(
                            bookingId: 'JOB-8821',
                            currentUserId: 'worker',
                          );
                          BookingChatBottomSheet.show(context, chatService: chatService);
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  // Swipe to Mark Arrived Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(
                            context, '/worker/jobs/mark-arrival');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.building2, size: 20),
                          SizedBox(width: 10),
                          Text(
                            'mark_arrived_at_location'.tr(context),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
