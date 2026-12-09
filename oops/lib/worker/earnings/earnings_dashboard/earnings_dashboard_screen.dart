import 'package:oops/widgets/lucide_3d.dart';
// File: lib/worker/earnings/earnings_dashboard/earnings_dashboard_screen.dart
//
// Worker earnings, computed from the worker's own completed jobs (jobs the
// customer has confirmed). Nothing here is sample data: totals, the 7-day bars
// and the recent-jobs list all come from the same bookings the Work screen uses.

import '../../../utils/localized_labels.dart';
import '../../../services/language_service.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/theme/app_colors.dart';
import '../../../config/demo_mode.dart';
import '../../../l10n/app_translations.dart';
import '../../../models/booking_model.dart';
import '../../../services/booking_service.dart';
import '../../../shared/utils/category_helper.dart';
import '../../../utils/extensions.dart';
import '../../../widgets/app_loader.dart';
import '../../../widgets/friendly_error_view.dart';
import '../../../widgets/language_selector_widget.dart';
import '../../../widgets/network_image_x.dart';
import '../../widgets/worker_bottom_navigation_bar.dart';

class WorkerEarningsDashboardScreen extends StatefulWidget {
  const WorkerEarningsDashboardScreen({super.key});

  @override
  State<WorkerEarningsDashboardScreen> createState() =>
      _WorkerEarningsDashboardScreenState();
}

class _WorkerEarningsDashboardScreenState
    extends State<WorkerEarningsDashboardScreen> {
  static const _icons = 'assets/icons/doodle/';

  bool _loading = true;
  String? _error;
  List<_Earned> _jobs = [];
  bool _sample = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final all = await BookingService.instance.fetchWorkerBookings(pageSize: 50);
      final done = all.where((b) => b.isCustomerConfirmed && !b.isCancelled).map((b) {
        final amount = b.finalPrice ?? b.estimatedPrice ?? 0;
        final when = DateTime.tryParse(b.completedAt ?? '') ??
            DateTime.tryParse(b.scheduledDate ?? '');
        return _Earned(b.serviceSnapshot.name, b.serviceSnapshot.categorySlug, amount.toDouble(), when);
      }).toList()
        ..sort((a, b) => (b.when ?? DateTime(2000)).compareTo(a.when ?? DateTime(2000)));
      if (!mounted) return;
      // Demo switch: with no finished jobs yet, show clearly-marked sample figures.
      final useSample = done.isEmpty && DemoMode.enabled;
      setState(() {
        _jobs = useSample ? _sampleJobs() : done;
        _sample = useSample;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  static List<_Earned> _sampleJobs() {
    final now = DateTime.now();
    DateTime ago(int d) => DateTime(now.year, now.month, now.day).subtract(Duration(days: d));
    return [
      _Earned('Ceiling Fan Installation', 'electrical', 450, now),
      _Earned('Tap Repair', 'plumbing', 349, ago(1)),
      _Earned('AC Service', 'ac-repair', 899, ago(1)),
      _Earned('Deep Home Cleaning', 'cleaning', 1499, ago(3)),
      _Earned('MCB Replacement', 'electrical', 600, ago(4)),
      _Earned('Switch Board Repair', 'electrical', 520, ago(6)),
      _Earned('Interior Painting', 'painting', 2400, ago(12)),
    ];
  }

  double _sumSince(DateTime from) => _jobs
      .where((j) => j.when != null && !j.when!.isBefore(from))
      .fold(0.0, (s, j) => s + j.amount);

  static String _rupees(double v) {
    final n = v.round().toString();
    // Indian digit grouping: 1,48,250
    if (n.length <= 3) return '₹$n';
    final last3 = n.substring(n.length - 3);
    var rest = n.substring(0, n.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    return '₹${parts.join(',')},$last3';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Lucide3D.asset('${_icons}purse.png', width: 30, height: 30),
            const SizedBox(width: 10),
            Text(
              'earnings'.tr(context),
              style: const TextStyle(
                color: AppColors.slate900,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Lucide3D.asset('${_icons}globe_with_meridians.png', width: 30, height: 30),
            tooltip: 'Select Language',
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
          IconButton(
            icon: const Icon(LucideIcons.refreshCw, color: AppColors.slate500),
            onPressed: _load,
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const AppLoader()
            : _error != null
                ? _buildError()
                : RefreshIndicator(
                    onRefresh: _load,
                    color: AppColors.primary,
                    child: _jobs.isEmpty ? _buildEmpty() : _buildContent(),
                  ),
      ),
      bottomNavigationBar: const WorkerBottomNavigationBar(currentIndex: 3),
    );
  }

  Widget _buildError() => FriendlyErrorView(onRetry: _load);

  Widget _buildEmpty() => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.18),
          Center(child: Lucide3D.asset('${_icons}purse.png', width: 64, height: 64)),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'earn_none'.tr(context),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 16, height: 1.35, fontWeight: FontWeight.w700, color: AppColors.slate600),
            ),
          ),
        ],
      );

  Widget _buildContent() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: now.weekday - 1));
    final monthStart = DateTime(now.year, now.month, 1);
    final total = _jobs.fold(0.0, (s, j) => s + j.amount);

    // last 7 days (oldest -> today)
    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
    final perDay = days
        .map((d) => _jobs
            .where((j) =>
                j.when != null &&
                j.when!.year == d.year &&
                j.when!.month == d.month &&
                j.when!.day == d.day)
            .fold(0.0, (s, j) => s + j.amount))
        .toList();
    final maxDay = perDay.fold(0.0, (m, v) => v > m ? v : m);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        if (_sample)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.warningSurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.info, size: 18, color: AppColors.warningDark),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Sample data for demo',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.warningDark)),
                ),
              ],
            ),
          ),
        // Total
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Row(
            children: [
              Lucide3D.asset('${_icons}purse.png', width: 48, height: 48),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('earn_total'.tr(context),
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate500)),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(_rupees(total),
                          style: const TextStyle(
                              fontSize: 24,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              color: AppColors.successDark)),
                    ),
                    const SizedBox(height: 2),
                    Text('${_jobs.length} ${'earn_jobs_done'.tr(context)}',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate600)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Today / week / month
        Row(
          children: [
            _period('earn_today'.tr(context), _sumSince(today)),
            const SizedBox(width: 10),
            _period('earn_week'.tr(context), _sumSince(weekStart)),
            const SizedBox(width: 10),
            _period('earn_month'.tr(context), _sumSince(monthStart)),
          ],
        ),
        const SizedBox(height: 22),
        // 7-day bars
        Text('earn_last7'.tr(context),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.slate900)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.slate200),
          ),
          child: SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (perDay[i] > 0)
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(_rupees(perDay[i]),
                                style: const TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.slate700)),
                          ),
                        const SizedBox(height: 4),
                        Container(
                          width: 22,
                          height: perDay[i] <= 0 || maxDay <= 0 ? 6 : 8 + 84 * (perDay[i] / maxDay),
                          decoration: BoxDecoration(
                            color: perDay[i] > 0 ? AppColors.successDark : AppColors.slate200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(_weekday(days[i].weekday),
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: i == 6 ? FontWeight.w800 : FontWeight.w600,
                                color: i == 6 ? AppColors.slate900 : AppColors.slate500)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        // Recent jobs
        Text('earn_recent'.tr(context),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.slate900)),
        const SizedBox(height: 12),
        for (var i = 0; i < _jobs.length && i < 6; i++) _jobRow(_jobs[i], i),
        const SizedBox(height: 8),
        Text('earn_note'.tr(context),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
      ],
    );
  }

  Widget _period(String label, double v) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.slate100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(_rupees(v),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900)),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate500)),
              ),
            ],
          ),
        ),
      );

  Widget _jobRow(_Earned e, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 56,
              height: 48,
              child: NetworkImageX(
                CategoryHelper.getVariedServiceImageUrl(
                  '',
                  e.categorySlug,
                  e.name,
                  variant: index,
                ),
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.slate100,
                  padding: const EdgeInsets.all(8),
                  child: Lucide3D.asset('${_icons}toolbox.png'),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.slate900)),
                const SizedBox(height: 2),
                Text(e.when == null ? '' : e.when!.toIso8601String().prettyDate,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.slate500)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('+${_rupees(e.amount)}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.successDark)),
        ],
      ),
    );
  }

  static String _weekday(int d) =>
      LocalizedLabels.weekdayShort(d, LanguageService.instance.currentLanguageCode);
}

class _Earned {
  final String name;
  final String categorySlug;
  final double amount;
  final DateTime? when;
  _Earned(this.name, this.categorySlug, this.amount, this.when);
}
