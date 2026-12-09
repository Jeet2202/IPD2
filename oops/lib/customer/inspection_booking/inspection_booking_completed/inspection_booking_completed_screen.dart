// File:
// lib/customer/inspection_booking/inspection_booking_completed/inspection_booking_completed_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../l10n/app_translations.dart';

class InspectionBookingCompletedScreen extends StatefulWidget {
  const InspectionBookingCompletedScreen({super.key});

  @override
  State<InspectionBookingCompletedScreen> createState() => _InspectionBookingCompletedScreenState();
}

class _InspectionBookingCompletedScreenState extends State<InspectionBookingCompletedScreen> {
  int _userRating = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text('booking_complete'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(20.0),
          child: Column(
            children: [
              SizedBox(height: 10),

              // ── Success Celebration Graphic ───────────────────────────
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.green100,
                  shape: BoxShape.circle,
                ),
                child: Icon(LucideIcons.badgeCheck, size: 60, color: AppColors.green600),
              ),

              SizedBox(height: 18),

              Text('repair_successfully_completed'.tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.slate900, letterSpacing: -0.4),
              ),

              SizedBox(height: 6),

              Text('your_main_db_box_repair'.tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.slate500, height: 1.4),
              ),

              SizedBox(height: 28),

              // ── Rating Professional Card ──────────────────────────────
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.slate200),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  children: [
                    Text('rate_sunils_work'.tr(context), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                    SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final starIndex = index + 1;
                        return IconButton(
                          icon: Icon(
                            starIndex <= _userRating ? Icons.star_rounded : Icons.star_outline_rounded,
                            color: AppColors.starRating,
                            size: 32,
                          ),
                          onPressed: () => setState(() => _userRating = starIndex),
                        );
                      }),
                    ),

                    SizedBox(height: 6),
                    Text('great_quality_work'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.green600)),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // ── Payment & Invoice Summary ──────────────────────────────
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('total_amount_paid'.tr(context), style: TextStyle(fontSize: 14, color: AppColors.slate500)),
                        Text('485000'.tr(context), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      ],
                    ),
                    SizedBox(height: 16),
                    Divider(color: AppColors.slate100, height: 1),
                    SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pushNamed(context, AppRoutes.bookingDetails),
                            icon: Icon(LucideIcons.receipt, size: 18),
                            label: Text('download_invoice'.tr(context)),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              side: BorderSide(color: AppColors.slate200),
                              foregroundColor: AppColors.slate900,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pushNamed(context, AppRoutes.inspectionReport),
                            icon: Icon(Icons.assessment_outlined, size: 18),
                            label: Text('full_report'.tr(context)),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              side: BorderSide(color: AppColors.slate200),
                              foregroundColor: AppColors.slate900,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 28),

              // ── Action Buttons ─────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.customerHome, (route) => false);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text('return_to_home'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),

              SizedBox(height: 12),

              TextButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.customerServices),
                child: Text('book_another_inspection_service'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ),

              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
