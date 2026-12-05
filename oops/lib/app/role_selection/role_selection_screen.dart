// File: lib/app/role_selection/role_selection_screen.dart

import '../../widgets/ally_logo.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_translations.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),

              // App Logo
              AllyLogo(size: 90),

              const SizedBox(height: 20),
              Text('who_are_you'.tr(context),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate900,
                ),
              ),
              const SizedBox(height: 6),
              Text('select_your_role_to_get'.tr(context),
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.slate500,
                ),
              ),

              const Spacer(),

              // ── Customer Card ──────────────────────────────────────────
              _RoleCard(
                icon: Icons.person_search_rounded,
                title: 'I\'m a Customer',
                subtitle: 'Book trusted home services\nnear you instantly',
                iconBgColor: AppColors.primarySurface,
                iconColor: AppColors.primary,
                borderColor: AppColors.primary,
                onTap: () {
                  Navigator.pushReplacementNamed(
                      context, '/customer/onboarding/1');
                },
              ),

              const SizedBox(height: 16),

              // ── Worker Card ────────────────────────────────────────────
              _RoleCard(
                icon: LucideIcons.hardHat,
                title: 'I\'m a Worker / Partner',
                subtitle: 'Join as an electrician, plumber,\npainter or other tradesman',
                iconBgColor: AppColors.successSurface,
                iconColor: AppColors.success,
                borderColor: AppColors.success,
                onTap: () {
                  Navigator.pushReplacementNamed(context, '/worker/auth/login');
                },
              ),

              const SizedBox(height: 40),

              // Dev hint row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.slate50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.slate200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.lock,
                            size: 13, color: AppColors.slate400),
                        SizedBox(width: 6),
                        Text('worker_demo_9876543210_partner123'.tr(context),
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.slate400,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconBgColor;
  final Color iconColor;
  final Color borderColor;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconBgColor,
    required this.iconColor,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor.withOpacity(0.4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: borderColor.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(icon, color: iconColor, size: 30),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.slate500,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight,
                size: 16, color: borderColor),
          ],
        ),
      ),
    );
  }
}
