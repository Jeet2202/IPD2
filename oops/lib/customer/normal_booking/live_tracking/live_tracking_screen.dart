// File:
// lib/customer/normal_booking/live_tracking/live_tracking_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../l10n/app_translations.dart';

class LiveTrackingScreen extends StatelessWidget {
  const LiveTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(      body: Stack(
        children: [
          // ── Map Canvas Placeholder ──────────────────────────────────
          Positioned.fill(
            child: Container(
              color: AppColors.slate200,
              child: Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: _TrackingMapPainter())),
                  // Top Floating Back Button
                  Positioned(
                    top: 48,
                    left: 20,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 10),
                          ],
                        ),
                        child: Icon(LucideIcons.arrowLeft, color: AppColors.slate900, size: 20),
                      ),
                    ),
                  ),
                  // Top Floating Status Chip
                  Positioned(
                    top: 48,
                    right: 20,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 10),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.directions_bike_rounded, size: 16, color: AppColors.primary),
                          SizedBox(width: 6),
                          Text('18_km_away'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom Sheet Tracking Information Card ─────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 24, offset: const Offset(0, -6)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle Bar
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.slate300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Arrival Banner Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ramesh_is_on_the_way'.tr(context), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900)),
                          SizedBox(height: 2),
                          Text('est_arrival_in_12_minutes'.tr(context), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: AppColors.green100, borderRadius: BorderRadius.circular(10)),
                        child: Text('on_time'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.green600)),
                      ),
                    ],
                  ),

                  SizedBox(height: 18),
                  Divider(color: AppColors.slate100, height: 1),
                  SizedBox(height: 16),

                  // Worker Strip
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.primaryTint,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary, width: 1.5),
                        ),
                        child: Icon(LucideIcons.user, size: 30, color: AppColors.primary),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ramesh_kumar'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                            SizedBox(height: 2),
                            Text('hero_splendor_ka05ex4921'.tr(context), style: TextStyle(fontSize: 12, color: AppColors.slate500)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.primarySurface, shape: BoxShape.circle),
                          child: Icon(LucideIcons.phone, color: AppColors.primary, size: 20),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('calling_technician_ramesh_kumar_91'.tr(context)), backgroundColor: AppColors.green600),
                          );
                        },
                      ),
                      IconButton(
                        icon: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.primarySurface, shape: BoxShape.circle),
                          child: Icon(Icons.chat_bubble_outline_rounded, color: AppColors.primary, size: 20),
                        ),
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.customerChat),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  // Action Buttons: Share Location & Cancel
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('live_tracking_link_copied_to'.tr(context))),
                            );
                          },
                          icon: Icon(LucideIcons.mapPin, size: 18),
                          label: Text('share_live_status'.tr(context)),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(color: AppColors.slate200),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text('service_start_otp'.tr(context)),
                                content: Text('share_code_4829_with_technician'.tr(context)),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: Text('ok'.tr(context))),
                                ],
                              ),
                            );
                          },
                          icon: Icon(LucideIcons.qrCode, size: 18),
                          label: Text('show_otp_4829'.tr(context)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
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

class _TrackingMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.slate300
      ..strokeWidth = 1;
    for (double i = 0; i < size.width; i += 30) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), gridPaint);
    }
    for (double j = 0; j < size.height; j += 30) {
      canvas.drawLine(Offset(0, j), Offset(size.width, j), gridPaint);
    }

    // Route path line
    final routePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width * 0.25, size.height * 0.3)
      ..lineTo(size.width * 0.5, size.height * 0.45)
      ..lineTo(size.width * 0.65, size.height * 0.6);
    canvas.drawPath(path, routePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
