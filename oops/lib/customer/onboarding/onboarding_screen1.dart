// File: lib/customer/onboarding/onboarding_screen1.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../app/routes/app_routes.dart';
import 'onboarding_widgets.dart';
import '../../l10n/app_translations.dart';

class OnboardingPage1 extends StatelessWidget {
  const OnboardingPage1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar ─────────────────────────────────────────────
            OnboardingTopBar(
              onSkip: () => Navigator.pushReplacementNamed(
                  context, AppRoutes.customerLogin),
            ),

            // ── Illustration ─────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      height: 270,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            top: 22,
                            right: 24,
                            child: OnboardingFloatingBadge(
                              icon: Icons.star_rounded,
                              iconColor: AppColors.starRating,
                              label: '4.9 Rating',
                            ),
                          ),
                          Positioned(
                            bottom: 24,
                            left: 24,
                            child: OnboardingFloatingBadge(
                              icon: LucideIcons.badgeCheck,
                              iconColor: AppColors.success,
                              label: 'Verified Pro',
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.18),
                                  blurRadius: 28,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: const Icon(
                              LucideIcons.hardHat,
                              size: 62,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 36),

                    Text('book_trustednprofessionals'.tr(context),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.slate900,
                        letterSpacing: -0.6,
                        height: 1.25,
                      ),
                    ),

                    const SizedBox(height: 14),

                    Text('find_skilled_electricians_plumbersncarpenters_and'.tr(context),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: AppColors.slate500,
                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),

            // ── Bottom Navigation ────────────────────────────────────
            OnboardingBottomNav(
              activePage: 0,
              totalPages: 3,
              showBack: false,
              onNext: () => Navigator.pushReplacementNamed(
                  context, '/customer/onboarding/2'),
            ),
          ],
        ),
      ),
    );
  }
}
