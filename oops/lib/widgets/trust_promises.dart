import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import '../l10n/app_translations.dart';

/// Compact trust strip for the customer home (Urban Company states its
/// guarantees before the first booking). Three icon + short-line columns,
/// no card and no heading. Static, localized copy.
class TrustPromises extends StatelessWidget {
  const TrustPromises({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String)>[
      (LucideIcons.shieldCheck, 'promise_verified'.tr(context)),
      (LucideIcons.badgeIndianRupee, 'promise_upfront_price'.tr(context)),
      (LucideIcons.headset, 'promise_support'.tr(context)),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (icon, label) in items)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                children: [
                  Icon(icon, size: 22, color: AppColors.textPrimary),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      height: 1.3,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
