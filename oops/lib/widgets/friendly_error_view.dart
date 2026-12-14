import 'package:flutter/material.dart';
import 'lucide_3d.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app/theme/app_colors.dart';
import '../l10n/app_translations.dart';

/// One calm, plain-language error state with a retry button. The technical
/// error (status codes, exceptions) is for the logs, never for the user.
class FriendlyErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  final String messageKey;
  const FriendlyErrorView({
    super.key,
    required this.onRetry,
    this.messageKey = 'failed_to_load_dashboard',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lucide3D.asset('assets/icons/fluent/cross_mark.png', width: 56, height: 56),
            const SizedBox(height: 16),
            Text(
              messageKey.tr(context),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 18, height: 1.3, fontWeight: FontWeight.w700, color: AppColors.slate700),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 46,
              child: ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(LucideIcons.refreshCw, size: 20),
                label: Text('retry'.tr(context),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.successDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
