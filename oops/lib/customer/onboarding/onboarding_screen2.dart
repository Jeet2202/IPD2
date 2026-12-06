// File: lib/customer/onboarding/onboarding_screen2.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../app/routes/app_routes.dart';
import 'onboarding_widgets.dart';
import '../../l10n/app_translations.dart';

class OnboardingPage2 extends StatelessWidget {
  const OnboardingPage2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar ──────────────────────────────────────────────
            OnboardingTopBar(
              onSkip: () => Navigator.pushReplacementNamed(
                  context, AppRoutes.customerLogin),
            ),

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
                        color: AppColors.sky50,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned(
                            top: 22,
                            left: 24,
                            child: OnboardingFloatingBadge(
                              icon: LucideIcons.circleCheck,
                              iconColor: AppColors.success,
                              label: 'Zero Hidden Cost',
                            ),
                          ),
                          Positioned(
                            bottom: 24,
                            right: 24,
                            child: OnboardingFloatingBadge(
                              icon: LucideIcons.shield,
                              iconColor: AppColors.primary,
                              label: 'Price Guarantee',
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.accentSky
                                          .withOpacity(0.18),
                                      blurRadius: 28,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  LucideIcons.receipt,
                                  size: 62,
                                  color: AppColors.accentSky,
                                ),
                              ),
                              SizedBox(height: 16),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 18, vertical: 9),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: AppColors.sky200,
                                      width: 1.5),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('estimated'.tr(context),
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: AppColors.slate500)),
                                    Text('299'.tr(context),
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primary,
                                        )),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 36),

                    Text('transparent_pricing'.tr(context),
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

                    Text('know_estimated_market_prices_beforenconfirming'.tr(context),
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
              activePage: 1,
              totalPages: 3,
              showBack: true,
              onBack: () => Navigator.pushReplacementNamed(
                  context, '/customer/onboarding/1'),
              onNext: () => Navigator.pushReplacementNamed(
                  context, '/customer/onboarding/3'),
            ),
          ],
        ),
      ),
    );
  }
}
