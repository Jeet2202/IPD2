// File: lib/customer/onboarding/onboarding_widgets.dart
// Shared widgets used across all onboarding screens.

import '../../widgets/ally_logo.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_translations.dart';

// ── Floating Badge ────────────────────────────────────────────────────────────
class OnboardingFloatingBadge extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;

  const OnboardingFloatingBadge({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: iconColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.slate900,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Bottom Navigation Bar ─────────────────────────────────────────────────────
class OnboardingBottomNav extends StatelessWidget {
  final int activePage;
  final int totalPages;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final bool showBack;
  final String nextLabel;

  const OnboardingBottomNav({
    super.key,
    required this.activePage,
    required this.totalPages,
    required this.onNext,
    this.onBack,
    this.showBack = true,
    this.nextLabel = 'Next',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.slate100, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ── Animated Page Dots ────────────────────────
          Row(
            children: List.generate(totalPages, (i) {
              final isActive = i == activePage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(right: 6),
                width: isActive ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : AppColors.slate200,
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),

          // ── Nav Buttons ───────────────────────────────
          // Flexible + scaleDown: on narrow screens, large text or longer
          // translations the buttons shrink instead of overflowing the row.
          Flexible(
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showBack && onBack != null) ...[
                      OnboardingNavButton(
                        label: 'Back',
                        icon: LucideIcons.arrowLeft,
                        isOutlined: true,
                        onTap: onBack!,
                      ),
                      const SizedBox(width: 12),
                    ],
                    OnboardingNavButton(
                      label: nextLabel,
                      icon: LucideIcons.arrowRight,
                      isOutlined: false,
                      onTap: onNext,
                      iconOnRight: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Nav Button ────────────────────────────────────────────────────────────────
class OnboardingNavButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isOutlined;
  final bool iconOnRight;
  final VoidCallback onTap;

  const OnboardingNavButton({
    super.key,
    required this.label,
    required this.icon,
    required this.isOutlined,
    required this.onTap,
    this.iconOnRight = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor =
        isOutlined ? AppColors.slate600 : Colors.white;

    final children = iconOnRight
        ? <Widget>[
            Text(label,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textColor)),
            const SizedBox(width: 6),
            Icon(icon, size: 18, color: textColor),
          ]
        : <Widget>[
            Icon(icon, size: 18, color: textColor),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textColor)),
          ];

    final content = Row(mainAxisSize: MainAxisSize.min, children: children);

    if (isOutlined) {
      return OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.slate300, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: content,
      );
    }

    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: content,
    );
  }
}

// ── Logo Top Bar ──────────────────────────────────────────────────────────────
class OnboardingTopBar extends StatelessWidget {
  final VoidCallback? onSkip; // null = hide skip button

  const OnboardingTopBar({super.key, this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo chip
          Row(
            children: [
              AllyLogo(size: 32),
              const SizedBox(width: 8),
              Text('ally'.tr(context),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate900,
                ),
              ),
            ],
          ),
          // Skip button or spacer
          if (onSkip != null)
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.slate500,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side:
                      const BorderSide(color: AppColors.slate200, width: 1),
                ),
              ),
              child: Text('skip'.tr(context),
                  style:
                      TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            )
          else
            const SizedBox(width: 60),
        ],
      ),
    );
  }
}
