// File: lib/worker/earnings/payout_history/payout_history_screen.dart

import '../../../config/demo_mode.dart';
import '../../widgets/coming_soon_view.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';
import '../../../widgets/language_selector_widget.dart';

class WorkerPayoutHistoryScreen extends StatefulWidget {
  const WorkerPayoutHistoryScreen({super.key});

  @override
  State<WorkerPayoutHistoryScreen> createState() =>
      _WorkerPayoutHistoryScreenState();
}

class _WorkerPayoutHistoryScreenState extends State<WorkerPayoutHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Map<String, String>> get _completedPayouts => [
    {
      'id': 'PAY-992182',
      'bank': 'mock_bank_name_sbi_ending'.tr(context),
      'amount': '₹ 12,400',
      'date': '28 Jul 2026, 10:30 AM',
      'utr': 'UTR4901928301',
      'status': 'completed'.tr(context),
    },
    {
      'id': 'PAY-991204',
      'bank': 'mock_bank_name_sbi_ending'.tr(context),
      'amount': '₹ 9,850',
      'date': '21 Jul 2026, 10:30 AM',
      'utr': 'UTR3810294812',
      'status': 'completed'.tr(context),
    },
    {
      'id': 'PAY-989102',
      'bank': 'mock_bank_name_sbi_ending'.tr(context),
      'amount': '₹ 14,200',
      'date': '14 Jul 2026, 10:30 AM',
      'utr': 'UTR2910394810',
      'status': 'completed'.tr(context),
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Demo data switch: without it this screen has no real data to show.
    if (!DemoMode.enabled) return const WorkerComingSoonScreen(titleKey: 'earnings');
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'earnings'.tr(context),
          style: const TextStyle(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.globe, color: AppColors.primary),
            tooltip: 'Select Language',
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.slate500,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: [
            Tab(text: 'completed'.tr(context)),
            Tab(text: 'pending'.tr(context)),
            Tab(text: 'cancelled_bookings'.tr(context)),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabController,
          children: [
            // Completed Payouts List
            ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              itemCount: _completedPayouts.length,
              itemBuilder: (ctx, idx) {
                final pay = _completedPayouts[idx];
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: AppColors.slate100, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 12,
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
                              color: AppColors.successSurface,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'successful_settlement'.tr(context),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.success,
                              ),
                            ),
                          ),
                          Text(
                            pay['amount']!,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.slate900,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text(
                        pay['bank']!,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'date_prefix'.tr(context).replaceAll('{}', pay['date'] ?? ''),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.slate500,
                        ),
                      ),
                      Text(
                        'ref_utr_prefix'.tr(context).replaceAll('{}', pay['utr'] ?? ''),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.slate400,
                        ),
                      ),

                      const SizedBox(height: 14),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ref_prefix'.tr(context).replaceAll('{}', pay['id'] ?? ''),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('downloading_payout_statement'.tr(context)),
                                  backgroundColor: AppColors.primary,
                                ),
                              );
                            },
                            icon: const Icon(LucideIcons.download, size: 14),
                            label: Text('download_receipt'.tr(context)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            // Pending Tab Empty View
            _buildEmptyState('no_pending_payouts'.tr(context)),

            // Failed Tab Empty View
            _buildEmptyState('no_failed_payouts'.tr(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.circleCheck,
              size: 54, color: AppColors.slate300),
          const SizedBox(height: 12),
          Text(
            msg,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.slate500,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
