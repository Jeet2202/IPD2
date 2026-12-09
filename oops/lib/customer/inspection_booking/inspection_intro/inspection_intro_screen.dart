// File:
// lib/customer/inspection_booking/inspection_intro/inspection_intro_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../l10n/app_translations.dart';

class InspectionIntroScreen extends StatelessWidget {
  const InspectionIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('expert_inspection'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Hero Banner Card ──────────────────────────────────
                Container(
                  padding: EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDeep,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black10,
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('unique_feature'.tr(context),
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ),
                            SizedBox(height: 10),
                            Text('${'not_sure_what'.tr(context)}s Wrong?',
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.4),
                            ),
                            SizedBox(height: 6),
                            Text('get_a_certified_expert_to'.tr(context),
                              style: TextStyle(fontSize: 12, color: AppColors.sky100, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.saved_search_rounded, color: Colors.white, size: 42),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 28),

                // ── Fee & Refund Notice Card ──────────────────────────
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primaryBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                        child: Icon(LucideIcons.banknote, color: Colors.white, size: 20),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('nominal_diagnosis_fee_99'.tr(context),
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900),
                            ),
                            SizedBox(height: 2),
                            Text('100_waived_off_when_you'.tr(context),
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 28),

                // ── How It Works Steps ────────────────────────────────
                Text('how_inspection_works'.tr(context),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
                ),
                SizedBox(height: 16),

                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.slate50,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: Column(
                    children: [
                      _StepItem(step: '1', title: 'Book Inspection', desc: 'Select problem category & preferred date/time slot.'),
                      SizedBox(height: 16),
                      _StepItem(step: '2', title: 'Expert Visits Site', desc: 'Certified technician arrives with diagnostic tools.'),
                      SizedBox(height: 16),
                      _StepItem(step: '3', title: 'Thorough Diagnosis', desc: 'Identifies root cause, required parts & labor.'),
                      SizedBox(height: 16),
                      _StepItem(step: '4', title: 'Digital Quotation Sent', desc: 'Receive detailed cost breakup on your app.'),
                      SizedBox(height: 16),
                      _StepItem(step: '5', title: 'Approve & Start Repair', desc: 'Repair starts only after your digital approval.'),
                    ],
                  ),
                ),

                SizedBox(height: 28),

                // ── Ally Guarantees ───────────────────────────────
                Text('why_choose_ally_inspection'.tr(context),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
                ),
                SizedBox(height: 14),

                const _BenefitRow(icon: LucideIcons.shieldCheck, title: 'No Hidden Charges', desc: 'You decide whether to proceed after seeing the full quotation.'),
                SizedBox(height: 10),
                const _BenefitRow(icon: LucideIcons.gauge, title: 'Express Arrival', desc: 'Expert arrives at your doorstep in under 45 minutes.'),
                SizedBox(height: 10),
                const _BenefitRow(icon: LucideIcons.shield, title: '30-Day Service Guarantee', desc: 'All diagnosed & approved repairs come with warranty.'),

                SizedBox(height: 100),
              ],
            ),
          ),

          // ── Sticky Book Inspection Button ───────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -4)),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.inspectionSchedule),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('book_inspection_99'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      SizedBox(width: 8),
                      Icon(LucideIcons.arrowRight, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final String step;
  final String title;
  final String desc;

  const _StepItem({required this.step, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
          child: Center(
            child: Text(step, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
          ),
        ),
        SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
              SizedBox(height: 2),
              Text(desc, style: TextStyle(fontSize: 12, color: AppColors.slate500, height: 1.3)),
            ],
          ),
        ),
      ],
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;

  const _BenefitRow({required this.icon, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textPrimary, size: 22),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                SizedBox(height: 2),
                Text(desc, style: TextStyle(fontSize: 11, color: AppColors.slate500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
