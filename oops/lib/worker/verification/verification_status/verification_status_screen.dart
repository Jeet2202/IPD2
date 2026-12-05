// File: lib/worker/verification/verification_status/verification_status_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

class WorkerVerificationStatusScreen extends StatelessWidget {
  const WorkerVerificationStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Verification Progress',
          style: TextStyle(
                        fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Status Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          LucideIcons.shieldCheck,
                          size: 36,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Overall Status',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.slate900,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildStatusBadge('In review', AppColors.warning),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Estimated review time: ~4 to 8 hours',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentSky,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Verification Milestones',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate900,
                  letterSpacing: -0.4,
                ),
              ),

              const SizedBox(height: 16),

              // Verification Progress Timeline
              _buildTimelineStep(
                title: 'Personal Information',
                subtitle: 'Name, Photo, Address & Contact Details',
                status: 'Verified',
                statusColor: AppColors.success,
                icon: LucideIcons.user,
                isCompleted: true,
                isLast: false,
              ),

              _buildTimelineStep(
                title: 'KYC Document Verification',
                subtitle: 'Aadhaar Card, PAN & Live Selfie',
                status: 'Pending Review',
                statusColor: AppColors.warning,
                icon: Icons.badge_rounded,
                isCompleted: false,
                isInProgress: true,
                isLast: false,
              ),

              _buildTimelineStep(
                title: 'Professional Details & Skills',
                subtitle: 'Trade experience & service area setup',
                status: 'Verified',
                statusColor: AppColors.success,
                icon: Icons.construction_rounded,
                isCompleted: true,
                isLast: false,
              ),

              _buildTimelineStep(
                title: 'Bank Account & Settlement',
                subtitle: 'Direct deposit account validation',
                status: 'Verified',
                statusColor: AppColors.success,
                icon: LucideIcons.landmark,
                isCompleted: true,
                isLast: false,
              ),

              _buildTimelineStep(
                title: 'Background Check & Police Clearance',
                subtitle: 'Safety verification check by partner agency',
                status: 'In Progress',
                statusColor: AppColors.accentSky,
                icon: LucideIcons.shieldCheck,
                isCompleted: false,
                isInProgress: true,
                isLast: true,
              ),

              const SizedBox(height: 24),

              // Legend Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildLegendItem('Verified', AppColors.success),
                    _buildLegendItem('Pending', AppColors.warning),
                    _buildLegendItem('Rejected', AppColors.error),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Contact Support Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/worker/support/help-center'),
                  icon: const Icon(LucideIcons.headset,
                      color: AppColors.primary),
                  label: const Text(
                    'Need Help? Contact Partner Support',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineStep({
    required String title,
    required String subtitle,
    required String status,
    required Color statusColor,
    required IconData icon,
    required bool isCompleted,
    bool isInProgress = false,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline Dot & Line
        Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppColors.successSurface
                    : (isInProgress
                        ? AppColors.warningSurface
                        : AppColors.slate100),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted
                      ? AppColors.success
                      : (isInProgress
                          ? AppColors.warning
                          : AppColors.slate300),
                  width: 2,
                ),
              ),
              child: Icon(
                isCompleted ? LucideIcons.check : icon,
                size: 20,
                color: isCompleted
                    ? AppColors.success
                    : (isInProgress
                        ? AppColors.warningDark
                        : AppColors.slate500),
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 46,
                color: isCompleted
                    ? AppColors.success
                    : AppColors.slate200,
              ),
          ],
        ),
        const SizedBox(width: 14),
        // Step Details Card
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slate100, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate900,
                        ),
                      ),
                    ),
                    _buildStatusBadge(status, statusColor),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.slate500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.slate600,
          ),
        ),
      ],
    );
  }
}
