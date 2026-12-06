// File: lib/customer/onboarding/onboarding_screen3.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../app/routes/app_routes.dart';
import 'onboarding_widgets.dart';
import '../../l10n/app_translations.dart';

class OnboardingPage3 extends StatelessWidget {
  const OnboardingPage3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar (no skip on last page) ───────────────────────
            const OnboardingTopBar(onSkip: null),

            // ── Illustration ─────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    SizedBox(height: 8),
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
                              icon: LucideIcons.search,
                              iconColor: AppColors.primary,
                              label: 'Find Issues Fast',
                            ),
                          ),
                          Positioned(
                            bottom: 24,
                            left: 24,
                            child: OnboardingFloatingBadge(
                              icon: LucideIcons.clipboardCheck,
                              iconColor: AppColors.success,
                              label: 'Diagnose First',
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.all(24),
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
                            child: Icon(
                              Icons.manage_search_rounded,
                              size: 62,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 36),

                    Text('inspection_beforenrepair'.tr(context),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.slate900,
                        letterSpacing: -0.6,
                        height: 1.25,
                      ),
                    ),

                    SizedBox(height: 14),

                    Text('${'not_sure_what_2'.tr(context)}s wrong? Book an inspection.\nLet professionals diagnose before repair.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: AppColors.slate500,
                        height: 1.6,
                      ),
                    ),

                    SizedBox(height: 28),
                  ],
                ),
              ),
            ),

            // ── Bottom Navigation ────────────────────────────────────
            OnboardingBottomNav(
              activePage: 2,
              totalPages: 3,
              showBack: true,
              nextLabel: 'Get Started',
              onBack: () => Navigator.pushReplacementNamed(
                  context, '/customer/onboarding/2'),
              onNext: () => Navigator.pushReplacementNamed(
                  context, AppRoutes.customerLogin),
            ),
          ],
        ),
      ),
    );
  }
}
