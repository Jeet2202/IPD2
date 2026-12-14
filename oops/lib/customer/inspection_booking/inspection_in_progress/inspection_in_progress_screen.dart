// File:
// lib/customer/inspection_booking/inspection_in_progress/inspection_in_progress_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../l10n/app_translations.dart';

class InspectionInProgressScreen extends StatefulWidget {
  const InspectionInProgressScreen({super.key});

  @override
  State<InspectionInProgressScreen> createState() => _InspectionInProgressScreenState();
}

class _InspectionInProgressScreenState extends State<InspectionInProgressScreen> {
  final List<Map<String, dynamic>> _steps = [
    {'title': 'Arrived at Location', 'time': '10:15 AM', 'done': true},
    {'title': 'Started Safety Audit & Testing', 'time': '10:18 AM', 'done': true},
    {'title': 'Testing Multimeter & Equipment', 'time': '10:25 AM', 'done': true},
    {'title': 'Identifying Root Cause of Issue', 'time': '10:32 AM', 'done': true},
    {'title': 'Preparing Digital Report & Quote', 'time': '10:40 AM', 'done': false, 'active': true},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('live_inspection_status'.tr(context),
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
                      child: Icon(Icons.saved_search_rounded, color: Colors.white, size: 30),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('diagnosis_active'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryTint)),
                          SizedBox(height: 2),
                          Text('inspecting_main_db_80'.tr(context), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── Inspector Profile Card ─────────────────────────────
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
                      width: 50,
                      height: 46,
                      decoration: BoxDecoration(color: AppColors.primaryTint, shape: BoxShape.circle),
                      child: Icon(LucideIcons.hardHat, size: 30, color: AppColors.textPrimary),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('sunil_verma'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                          SizedBox(height: 2),
                          Text('senior_inspector_on_site'.tr(context), style: TextStyle(fontSize: 12, color: AppColors.slate500)),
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
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── Timeline Card ───────────────────────────────────────
              Text('inspection_timeline'.tr(context), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.slate900)),
              SizedBox(height: 12),

              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  children: List.generate(_steps.length, (index) {
                    final step = _steps[index];
                    final isLast = index == _steps.length - 1;
                    final isDone = step['done'] as bool;
                    final isActive = step['active'] == true;

                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? AppColors.green600
                                      : (isActive ? AppColors.primary : AppColors.slate200),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: isDone
                                      ? Icon(LucideIcons.check, color: Colors.white, size: 14)
                                      : (isActive
                                          ? Container(width: 8, height: 8, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle))
                                          : null),
                                ),
                              ),
                              if (!isLast)
                                Expanded(
                                  child: Container(
                                    width: 2,
                                    margin: EdgeInsets.symmetric(vertical: 4),
                                    color: isDone ? AppColors.green600 : AppColors.slate200,
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(bottom: 18.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        step['title'] as String,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: isDone || isActive ? FontWeight.w800 : FontWeight.w500,
                                          color: isDone || isActive ? AppColors.slate900 : AppColors.slate400,
                                        ),
                                      ),
                                      Text(
                                        step['time'] as String,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isActive ? AppColors.primary : AppColors.slate400,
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
                  }),
                ),
              ),

              SizedBox(height: 24),

              // ── Inspector Notes Card ─────────────────────────────────
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.amber50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.amber300),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(LucideIcons.stickyNote, color: AppColors.warningDark, size: 20),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('live_observation_by_sunil'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.amber700)),
                          SizedBox(height: 2),
                          Text(
                            '"Detected thermal burn on 32A DP MCB terminal. Generating itemized repair quote..."',
                            style: TextStyle(fontSize: 12, color: AppColors.amber800, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 28),

              // ── Support Row ──────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.customerChat),
                      icon: Icon(LucideIcons.messageCircle, size: 18),
                      label: Text('chat_with_sunil'.tr(context)),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: AppColors.primary),
                        foregroundColor: AppColors.textPrimary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.helpSupport),
                      icon: Icon(LucideIcons.headset, size: 18),
                      label: Text('contact_support'.tr(context)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.inspectionReport),
                  icon: Icon(Icons.assessment_rounded, size: 20),
                  label: Text('view_diagnostic_report_quote'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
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
