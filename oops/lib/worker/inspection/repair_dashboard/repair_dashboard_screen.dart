// File: lib/worker/inspection/repair_dashboard/repair_dashboard_screen.dart

import '../../../config/demo_mode.dart';
import '../../widgets/coming_soon_view.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';

class WorkerRepairDashboardScreen extends StatefulWidget {
  const WorkerRepairDashboardScreen({super.key});

  @override
  State<WorkerRepairDashboardScreen> createState() =>
      _WorkerRepairDashboardScreenState();
}

class _WorkerRepairDashboardScreenState
    extends State<WorkerRepairDashboardScreen> {
  int _currentNavIndex = 1;

  List<Map<String, String>> get _repairs => [
    {
      'id': 'REPAIR-102',
      'customer': 'Pooja Sharma',
      'service': 'ac_water_leak_repair'.tr(context),
      'status': 'approved_ready_to_start'.tr(context),
      'statusColor': '0xFF10B981',
      'amount': '₹ 1,198',
      'address': 'dwarka_sec_15'.tr(context),
    },
    {
      'id': 'REPAIR-105',
      'customer': 'Vikram Singh',
      'service': 'main_db_board_wiring'.tr(context),
      'status': 'quotation_under_review'.tr(context),
      'statusColor': '0xFFF59E0B',
      'amount': '₹ 2,400',
      'address': 'green_park_main'.tr(context),
    },
    {
      'id': 'REPAIR-098',
      'customer': 'Sunil Verma',
      'service': 'mcb_switch_replacement'.tr(context),
      'status': 'completed_today'.tr(context),
      'statusColor': '0xFF2563EB',
      'amount': '₹ 850',
      'address': 'dwarka_sec_15'.tr(context),
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Demo data switch: without it this screen has no real data to show.
    if (!DemoMode.enabled) return const WorkerComingSoonScreen(titleKey: 'work');
    return Scaffold(      appBar: AppBar(        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'inspection_repair_dashboard'.tr(context),
          style: const TextStyle(
            color: AppColors.slate900,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.bell,
                color: AppColors.slate900),
            onPressed: () => Navigator.pushNamed(context, '/worker/notifications'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Metric Cards Grid
              Row(
                children: [
                  Expanded(
                    child: _buildMetricTile(
                      label: 'todays_repairs'.tr(context),
                      value: 'two_ready'.tr(context),
                      icon: LucideIcons.wrench,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricTile(
                      label: 'quotes_pending'.tr(context),
                      value: 'one_review'.tr(context),
                      icon: LucideIcons.hourglass,
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricTile(
                      label: 'completed_repairs'.tr(context),
                      value: 'eighteen_this_month'.tr(context),
                      icon: LucideIcons.circleCheck,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricTile(
                      label: 'est_revenue'.tr(context),
                      value: '₹ 14,450',
                      icon: LucideIcons.wallet,
                      color: AppColors.accentSky,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Repair Job List Header
              Text(
                'active_repairs_quotes'.tr(context),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate900,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 14),

              ..._repairs.map((r) {
                final color = Color(int.parse(r['statusColor']!));

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.slate100, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              r['status']!,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: color,
                              ),
                            ),
                          ),
                          Text(
                            r['amount']!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        r['service']!,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${r['customer']} • ${r['address']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.slate500,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.pushNamed(
                                    context, '/worker/inspection/submission');
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.slate300),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text('view_report'.tr(context),
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.slate600)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pushNamed(
                                    context, '/worker/jobs/start-work');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text('start_work'.tr(context),
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: BottomNavigationBar(
        currentIndex: _currentNavIndex,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.surface,
        elevation: 0,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        iconSize: 22,
        onTap: (idx) {
          if (idx == 0) {
            Navigator.pushReplacementNamed(context, '/worker/dashboard');
          } else if (idx == 1) {
            Navigator.pushReplacementNamed(context, '/worker/jobs/incoming');
          } else if (idx == 2) {
            Navigator.pushReplacementNamed(context, '/worker/earnings/dashboard');
          } else if (idx == 3) {
            Navigator.pushReplacementNamed(context, '/worker/profile');
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.layoutDashboard),
            label: 'home'.tr(context),
          ),
          BottomNavigationBarItem(
            icon: const Icon(LucideIcons.hammer),
            label: 'repairs'.tr(context),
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
      )),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate100, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.slate900,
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
