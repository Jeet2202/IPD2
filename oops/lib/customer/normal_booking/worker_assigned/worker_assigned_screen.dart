// File:
// lib/customer/normal_booking/worker_assigned/worker_assigned_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../l10n/app_translations.dart';

class WorkerAssignedScreen extends StatelessWidget {
  const WorkerAssignedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('worker_assigned'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top Confirmation Banner ──────────────────────────────
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.green100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.green300),
                ),
                child: Row(
                  children: [
                    Icon(LucideIcons.circleCheck, color: AppColors.green600, size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('worker_assigned_successfully'.tr(context),
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.green900),
                          ),
                          SizedBox(height: 2),
                          Text('your_professional_is_preparing_to'.tr(context),
                            style: TextStyle(fontSize: 12, color: AppColors.green700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── Worker Profile Card ──────────────────────────────────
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
                    Row(
                      children: [
                        Stack(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: AppColors.primaryTint,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.primary, width: 2),
                              ),
                              child: Icon(LucideIcons.user, size: 44, color: AppColors.textPrimary),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: EdgeInsets.all(3),
                                decoration: BoxDecoration(color: AppColors.green600, shape: BoxShape.circle),
                                child: Icon(LucideIcons.badgeCheck, size: 14, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('ramesh_kumar'.tr(context),
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
                              ),
                              SizedBox(height: 3),
                              Text('senior_electrician_6_yrs_exp'.tr(context),
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                              ),
                              SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.star_rounded, size: 16, color: AppColors.starRating),
                                  SizedBox(width: 4),
                                  Text('49'.tr(context),
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.slate900),
                                  ),
                                  Text('420_jobs_completed'.tr(context),
                                    style: TextStyle(fontSize: 12, color: AppColors.slate500),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 20),
                    Divider(color: AppColors.slate100, height: 1),
                    SizedBox(height: 16),

                    // Quick Action Buttons Row: Call, Chat, Live Tracking
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('calling_technician_ramesh_kumar_91'.tr(context)), backgroundColor: AppColors.green600),
                              );
                            },
                            icon: Icon(LucideIcons.phone, size: 18),
                            label: Text('call'.tr(context)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              padding: EdgeInsets.symmetric(vertical: 12),
                              side: BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pushNamed(context, AppRoutes.customerChat),
                            icon: Icon(LucideIcons.messageCircle, size: 18),
                            label: Text('chat'.tr(context)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              padding: EdgeInsets.symmetric(vertical: 12),
                              side: BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.pushNamed(context, AppRoutes.liveTracking),
                            icon: Icon(LucideIcons.navigation, size: 18),
                            label: Text('track'.tr(context)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // ── Arrival & Start Work OTP Banner ─────────────────────
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Icon(LucideIcons.timer, color: AppColors.textPrimary, size: 24),
                          SizedBox(height: 4),
                          Text('18_mins'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('work_start_verification_otp'.tr(context), style: TextStyle(fontSize: 12, color: AppColors.slate500)),
                          SizedBox(height: 2),
                          Text('4_8_2_9'.tr(context),
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.slate900, letterSpacing: 6),
                          ),
                          SizedBox(height: 2),
                          Text('share_this_code_with_ramesh'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.slate400)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // ── Service Info Card ────────────────────────────────────
              Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('service_booking_details'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('booking_id_3'.tr(context), style: TextStyle(fontSize: 13, color: AppColors.slate500)),
                        Text('ks94821'.tr(context), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                      ],
                    ),
                    SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('service'.tr(context), style: TextStyle(fontSize: 13, color: AppColors.slate500)),
                        Text('switchboard_wiring_repair'.tr(context), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                      ],
                    ),
                    SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('total_amount'.tr(context), style: TextStyle(fontSize: 13, color: AppColors.slate500)),
                        Text('377_cashupi_on_spot'.tr(context), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
