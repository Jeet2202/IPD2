// File: lib/worker/widgets/worker_bottom_navigation_bar.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../l10n/app_translations.dart';

class WorkerBottomNavigationBar extends StatelessWidget {
  final int currentIndex;

  const WorkerBottomNavigationBar({super.key, required this.currentIndex});

  void _onTabTapped(BuildContext context, int index) {
    if (index == currentIndex) return;

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, AppRoutes.workerDashboard);
        break;
      case 1:
        Navigator.pushReplacementNamed(context, AppRoutes.workerMarketplace);
        break;
      case 2:
        Navigator.pushReplacementNamed(context, AppRoutes.workerWork);
        break;
      case 3:
        Navigator.pushReplacementNamed(context, AppRoutes.workerEarnings);
        break;
      case 4:
        Navigator.pushReplacementNamed(context, AppRoutes.workerProfile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      // Keep tab labels at their designed size: with a large system font they
      // otherwise truncate ("Marketpl...") on 360 dp phones.
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.surface,
        elevation: 0,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        iconSize: 26,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 10,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 10,
        ),
        onTap: (index) => _onTabTapped(context, index),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.layoutDashboard),
            label: 'home'.tr(context),
          ),
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.store),
            label: 'marketplace'.tr(context),
          ),
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.briefcase),
            label: 'work'.tr(context),
          ),
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.wallet),
            label: 'earnings'.tr(context),
          ),
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.user),
            label: 'profile'.tr(context),
          ),
        ],
      ),
      ),
    );
  }
}
