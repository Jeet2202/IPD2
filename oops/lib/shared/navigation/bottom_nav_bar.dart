import 'package:flutter/material.dart';
import '../../widgets/icon_3d.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_colors.dart';
import '../../l10n/app_translations.dart';

/// Customer bottom navigation — hairline top border (no heavy shadow),
/// Lucide icons, bold active label. Same constructor as before.
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        selectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
        iconSize: 22,
        elevation: 0,
        items: [
          BottomNavigationBarItem(
            icon: const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Icon3D('house', size: 24, opacity: 0.55),
            ),
            activeIcon: const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Icon3D('house', size: 28),
            ),
            label: 'home'.tr(context),
          ),
          BottomNavigationBarItem(
            icon: const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Icon3D('spiral_calendar', size: 24, opacity: 0.55),
            ),
            activeIcon: const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Icon3D('spiral_calendar', size: 28),
            ),
            label: 'my_bookings'.tr(context),
          ),
          BottomNavigationBarItem(
            icon: const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Icon3D('headphone', size: 24, opacity: 0.55),
            ),
            activeIcon: const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Icon3D('headphone', size: 28),
            ),
            label: 'support'.tr(context),
          ),
          BottomNavigationBarItem(
            icon: const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Icon3D('bust_in_silhouette', size: 24, opacity: 0.55),
            ),
            activeIcon: const Padding(
              padding: EdgeInsets.only(bottom: 3),
              child: Icon3D('bust_in_silhouette', size: 28),
            ),
            label: 'profile'.tr(context),
          ),
        ],
      ),
    );
  }
}
