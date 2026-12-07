import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import '../l10n/app_translations.dart';

/// "Our promises" trust strip for the customer home (Urban Company pattern:
/// state the guarantees before the first booking). Static, localized copy.
class TrustPromises extends StatelessWidget {
  const TrustPromises({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String)>[
      (LucideIcons.shieldCheck, 'promise_verified'.tr(context)),
      (LucideIcons.badgeIndianRupee, 'promise_upfront_price'.tr(context)),
      (LucideIcons.headset, 'promise_support'.tr(context)),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'our_promises'.tr(context),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          for (final (icon, label) in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.3,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
