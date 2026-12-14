import 'package:oops/widgets/lucide_3d.dart';
import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../l10n/app_translations.dart';

/// Honest placeholder for worker screens whose data is not wired to the
/// backend yet. These screens used to show invented balances and payouts; a
/// worker could mistake them for real money, so they now say so plainly.
class WorkerComingSoonScreen extends StatelessWidget {
  /// Translation key for the app-bar title.
  final String titleKey;
  const WorkerComingSoonScreen({super.key, this.titleKey = 'earnings'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(
          titleKey.tr(context),
          style: const TextStyle(
              color: AppColors.slate900, fontWeight: FontWeight.w800, fontSize: 20),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lucide3D.asset('assets/icons/doodle/hourglass_not_done.png',
                  width: 96, height: 96),
              const SizedBox(height: 20),
              Text(
                'coming_soon'.tr(context),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 20,
                    height: 1.35,
                    fontWeight: FontWeight.w800,
                    color: AppColors.slate700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
