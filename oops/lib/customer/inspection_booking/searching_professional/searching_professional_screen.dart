// File: lib/customer/inspection_booking/searching_professional/searching_professional_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../l10n/app_translations.dart';
import '../../../widgets/nearby_search_loader.dart';

class SearchingProfessionalScreen extends StatefulWidget {
  const SearchingProfessionalScreen({super.key});

  @override
  State<SearchingProfessionalScreen> createState() => _SearchingProfessionalScreenState();
}

class _SearchingProfessionalScreenState extends State<SearchingProfessionalScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.professionalAssigned);
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.x, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text('matching_expert_inspector'.tr(context),
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 20),

                    // ── Pin dropping on a map: "finding someone near you" ──
                    const NearbySearchLoader(size: 200),

                    SizedBox(height: 36),

                    // ── Title & Subtitle ──────────────────────────────
                    Text('assigning_certified_inspector'.tr(context),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.slate900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text('locating_toprated_diagnostic_specialists_equipped'.tr(context),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: AppColors.slate500, height: 1.4),
                    ),

                    SizedBox(height: 32),

                    // ── Live Search Checklist Card ─────────────────────
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.slate50,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.slate200),
                      ),
                      child: Column(
                        children: [
                          _buildStatusItem(title: 'Verifying inspection issue scope', isDone: true),
                          SizedBox(height: 14),
                          _buildStatusItem(title: 'Checking 4.8+ rated senior technicians', isDone: true),
                          SizedBox(height: 14),
                          _buildStatusItem(title: 'Reserving diagnostic tool kit & equipment', isDone: true),
                          SizedBox(height: 14),
                          _buildStatusItem(title: 'Assigning nearest expert to HSR Layout', isDone: false, isCurrent: true),
                        ],
                      ),
                    ),

                    SizedBox(height: 28),

                    // ── Estimated Waiting Timer Badge ──────────────────
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: AppColors.primaryBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text('est_waiting_time_0100_min'.tr(context),
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // ── Bottom Cancel Button ──────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(24, 10, 24, 20),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.error, width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text('cancel_request'.tr(context),
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.error),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem({required String title, required bool isDone, bool isCurrent = false}) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: isDone
                ? AppColors.green600
                : (isCurrent ? AppColors.primary : AppColors.slate300),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: isDone
                ? Icon(LucideIcons.check, color: Colors.white, size: 16)
                : (isCurrent
                    ? SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : null),
          ),
        ),
        SizedBox(width: 14),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isDone || isCurrent ? FontWeight.w700 : FontWeight.w500,
              color: isDone || isCurrent ? AppColors.slate900 : AppColors.slate400,
            ),
          ),
        ),
      ],
    );
  }
}
