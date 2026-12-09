import 'package:oops/widgets/lucide_3d.dart';
// File: lib/worker/widgets/worker_bottom_navigation_bar.dart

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

  /// Full-colour 3D picture per tab: dimmed when idle, full and larger when selected.
  BottomNavigationBarItem _item(BuildContext context, String asset, String labelKey) {
    final path = 'assets/icons/doodle/$asset.png';
    return BottomNavigationBarItem(
      icon: Opacity(opacity: 0.55, child: Lucide3D.asset(path, width: 30, height: 30)),
      activeIcon: Lucide3D.asset(path, width: 36, height: 36),
      label: labelKey.tr(context),
    );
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
        iconSize: 30,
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
          _item(context, 'house', 'home'),
          _item(context, 'clipboard', 'marketplace'),
          _item(context, 'hammer_and_wrench', 'work'),
          _item(context, 'purse', 'earnings'),
          _item(context, 'construction_worker', 'profile'),
        ],
      ),
      ),
    );
  }
}
