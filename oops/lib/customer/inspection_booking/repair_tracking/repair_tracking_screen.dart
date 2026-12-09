// File:
// lib/customer/inspection_booking/repair_tracking/repair_tracking_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../l10n/app_translations.dart';

class RepairTrackingScreen extends StatelessWidget {
  const RepairTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('live_repair_progress'.tr(context),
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
              // ── Active Status Highlight ──────────────────────────────
              Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: AppColors.black10, blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                      child: Icon(LucideIcons.wrench, color: Colors.white, size: 32),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('repair_in_progress'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryTint)),
                          SizedBox(height: 2),
                          Text('replacing_32a_mcb_65'.tr(context), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── Worker Header ────────────────────────────────────────
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: AppColors.primaryTint, shape: BoxShape.circle),
                      child: Icon(LucideIcons.hardHat, size: 28, color: AppColors.textPrimary),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('sunil_verma'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                          SizedBox(height: 2),
                          Text('est_25_mins_remaining'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.primarySurface, shape: BoxShape.circle),
                        child: Icon(LucideIcons.phone, color: AppColors.textPrimary, size: 18),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('calling_inspector_sunil_verma_91'.tr(context)), backgroundColor: AppColors.green600),
                        );
                      },
                    ),
                    IconButton(
                      icon: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppColors.primarySurface, shape: BoxShape.circle),
                        child: Icon(LucideIcons.messageCircle, color: AppColors.textPrimary, size: 18),
                      ),
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.customerChat),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── Repair OTP Card ──────────────────────────────────────
              Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('completion_verification_otp'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.slate500)),
                        SizedBox(height: 2),
                        Text('8_4_9_2'.tr(context), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.slate900, letterSpacing: 4)),
                      ],
                    ),
                    Icon(LucideIcons.shield, color: AppColors.green600, size: 28),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── Checklist & Progress Timeline ───────────────────────
              Text('active_repair_tasks'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
              SizedBox(height: 12),

              Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  children: [
                    _TaskRow(title: 'Inspection & Root Cause', isDone: true),
                    SizedBox(height: 12),
                    _TaskRow(title: 'Approved Revised Quotation (₹4,850)', isDone: true),
                    SizedBox(height: 12),
                    _TaskRow(title: 'Replacing burnt 32A DP MCB Breaker', isDone: false, isActive: true),
                    SizedBox(height: 12),
                    _TaskRow(title: 'Load Testing & Thermal Safety Audit', isDone: false),
                  ],
                ),
              ),

              SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.inspectionCompleted),
                  icon: Icon(LucideIcons.circleCheck, size: 20),
                  label: Text('complete_repair_view_summary'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green600,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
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

class _TaskRow extends StatelessWidget {
  final String title;
  final bool isDone;
  final bool isActive;

  const _TaskRow({required this.title, required this.isDone, this.isActive = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: isDone ? AppColors.green600 : (isActive ? AppColors.primary : AppColors.slate200),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isDone
                ? Icon(LucideIcons.check, color: Colors.white, size: 14)
                : (isActive ? Container(width: 6, height: 6, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle)) : null),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isDone || isActive ? FontWeight.w800 : FontWeight.w500,
              color: isDone || isActive ? AppColors.slate900 : AppColors.slate400,
            ),
          ),
        ),
      ],
    );
  }
}
