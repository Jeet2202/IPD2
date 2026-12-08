// File: lib/worker/work/worker_work_screen.dart
//
// Worker Work Module — displays all bookings assigned to the worker,
// segmented by lifecycle status, with lifecycle action capabilities.

import '../../shared/utils/category_helper.dart';
import '../../widgets/network_image_x.dart';
import '../../utils/extensions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../../l10n/app_translations.dart';
import '../../widgets/language_selector_widget.dart';
import '../../widgets/worker_voice_summary_button.dart';
import '../widgets/worker_bottom_navigation_bar.dart';
import 'worker_booking_detail_screen.dart';
import '../../widgets/app_loader.dart';

class WorkerWorkScreen extends StatefulWidget {
  const WorkerWorkScreen({super.key});

  @override
  State<WorkerWorkScreen> createState() => _WorkerWorkScreenState();
}

class _WorkerWorkScreenState extends State<WorkerWorkScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  bool _isLoading = true;
  String? _error;
  List<BookingModel> _allBookings = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadBookings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadBookings() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final bookings = await BookingService.instance.fetchWorkerBookings(pageSize: 50);
      if (!mounted) return;
      setState(() {
        _allBookings = bookings;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  List<BookingModel> get _activeBookings => _allBookings
      .where((b) => !b.isCustomerConfirmed && !b.isCancelled)
      .toList();

  List<BookingModel> get _waitingBookings =>
      _allBookings.where((b) => b.isWorkCompleted).toList();

  List<BookingModel> get _completedBookings =>
      _allBookings.where((b) => b.isCustomerConfirmed || b.isCancelled).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/icons/fluent/hammer_and_wrench.png', width: 30, height: 30),
            const SizedBox(width: 10),
            Text(
              'work'.tr(context),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          WorkerVoiceSummaryButton(
            screenName: 'my_jobs',
            getScreenData: () => {
              'active_jobs': _activeBookings.length,
              'pending_confirmation': _waitingBookings.length,
              'completed_jobs': _completedBookings.length,
              'total_jobs': _allBookings.length,
              if (_activeBookings.isNotEmpty) ...{
                'next_job_service': _activeBookings.first.serviceSnapshot.name,
                'next_job_status': _activeBookings.first.status,
              },
            },
          ),
          IconButton(
            icon: const Icon(LucideIcons.globe, color: AppColors.primary),
            tooltip: 'Select Language',
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
          IconButton(
            icon: const Icon(LucideIcons.refreshCw),
            onPressed: _loadBookings,
            tooltip: 'Refresh',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.slate900,
          unselectedLabelColor: AppColors.textHint,
          indicatorColor: AppColors.successDark,
          indicatorWeight: 3,
          tabs: [
            _tab('assets/icons/fluent/hammer_and_wrench.png', 'tab_active'.tr(context), _activeBookings.length),
            _tab('assets/icons/fluent/hourglass_not_done.png', 'tab_waiting'.tr(context), _waitingBookings.length),
            _tab('assets/icons/fluent/check_mark_button.png', 'tab_done'.tr(context), _completedBookings.length),
          ],
        ),
      ),
      body: _isLoading
          ? const AppLoader()
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(LucideIcons.cloudOff, size: 48, color: AppColors.error),
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Pull to refresh or try again.',
                        style: TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _loadBookings,
                        icon: const Icon(LucideIcons.refreshCw),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadBookings,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildList(_activeBookings, 'No active jobs assigned yet.'),
                      _buildList(_waitingBookings, 'No jobs waiting for confirmation.'),
                      _buildList(_completedBookings, 'No completed jobs yet.'),
                    ],
                  ),
                ),
      bottomNavigationBar: const WorkerBottomNavigationBar(currentIndex: 2),
    );
  }

  /// Picture + word + count, so a tab can be understood without reading.
  Tab _tab(String asset, String label, int count) {
    return Tab(
      height: 72,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(asset, width: 30, height: 30),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$label  $count',
              maxLines: 1,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<BookingModel> bookings, String emptyMessage) {
    if (bookings.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.20),
          Center(
            child: Column(
              children: [
                Image.asset('assets/icons/fluent/hourglass_not_done.png', width: 84, height: 84),
                const SizedBox(height: 16),
                Text(
                  'no_jobs_here'.tr(context),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.slate600),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        return _WorkerBookingCard(
          booking: bookings[index],
          variant: index,
          onTap: () async {
            final updated = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => WorkerBookingDetailScreen(booking: bookings[index]),
              ),
            );
            if (updated == true) _loadBookings();
          },
        );
      },
    );
  }
}

class _WorkerBookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;
  final int variant;

  const _WorkerBookingCard({required this.booking, required this.onTap, this.variant = 0});

  Color get _statusColor {
    if (booking.isCancelled) return AppColors.error;
    if (booking.isCustomerConfirmed) return AppColors.successDark;
    if (booking.isWorkCompleted) return AppColors.teal600;
    if (booking.isInProgress) return AppColors.amber800;
    if (booking.isArrived) return AppColors.violet600;
    if (booking.isWorkerEnRoute) return AppColors.aiAccent;
    if (booking.isAssigned) return AppColors.primary;
    return AppColors.slate400;
  }

  String _statusLabel(BuildContext c) {
    if (booking.isCancelled) return 'st_cancelled'.tr(c);
    if (booking.isCustomerConfirmed) return 'st_done'.tr(c);
    if (booking.isWorkCompleted) return 'st_waiting'.tr(c);
    if (booking.isInProgress) return 'st_working'.tr(c);
    if (booking.isArrived) return 'st_arrived'.tr(c);
    if (booking.isWorkerEnRoute) return 'st_en_route'.tr(c);
    if (booking.isAssigned) return 'st_assigned'.tr(c);
    return booking.status.humanized;
  }

  /// 0..5: how far along the job is (drives the progress dots).
  int get _step {
    if (booking.isCustomerConfirmed) return 5;
    if (booking.isWorkCompleted) return 4;
    if (booking.isInProgress) return 3;
    if (booking.isArrived) return 2;
    if (booking.isWorkerEnRoute) return 1;
    return 0;
  }

  /// (label, icon) of the next thing the worker should do.
  (String, IconData)? _action(BuildContext c) {
    if (booking.isAssigned) return ('act_start_travel'.tr(c), LucideIcons.navigation);
    if (booking.isWorkerEnRoute) return ('act_arrived'.tr(c), LucideIcons.mapPinCheck);
    if (booking.isArrived) return ('act_start_work'.tr(c), LucideIcons.play);
    if (booking.isInProgress) return ('act_finish_work'.tr(c), LucideIcons.circleCheck);
    if (booking.isWorkCompleted) return ('act_waiting_customer'.tr(c), LucideIcons.hourglass);
    if (booking.isCustomerConfirmed) return ('act_view_review'.tr(c), LucideIcons.star);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final action = _action(context);
    final waiting = booking.isWorkCompleted;
    final price = booking.estimatedPrice;
    final color = _statusColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: 88,
                    height: 88,
                    child: NetworkImageX(
                      CategoryHelper.getVariedServiceImageUrl(
                        '',
                        booking.serviceSnapshot.categorySlug,
                        booking.serviceSnapshot.name,
                        variant: variant,
                      ),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.slate100,
                        padding: const EdgeInsets.all(12),
                        child: Image.asset(
                          CategoryHelper.getCategory3dAsset(
                                booking.serviceSnapshot.categorySlug.isNotEmpty
                                    ? booking.serviceSnapshot.categorySlug
                                    : booking.serviceSnapshot.name,
                              ) ??
                              'assets/icons/fluent/toolbox.png',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.serviceSnapshot.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          height: 1.2,
                          color: AppColors.slate900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              _statusLabel(context),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!booking.isCancelled) ...[
              const SizedBox(height: 14),
              // Five dots: travelling, reached, working, finished, confirmed.
              Row(
                children: [
                  for (var i = 0; i < 5; i++) ...[
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: i < _step ? color : AppColors.slate200,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                    if (i < 4) const SizedBox(width: 4),
                  ],
                ],
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(LucideIcons.navigation, size: 18, color: AppColors.slate500),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    booking.addressSnapshot.shortAddress,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.slate600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (booking.scheduledDate != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Image.asset('assets/icons/fluent/spiral_calendar.png', width: 22, height: 22),
                  const SizedBox(width: 8),
                  Text(
                    '${booking.scheduledDate?.prettyDate}${booking.scheduledTime != null ? '  ${booking.scheduledTime}' : ''}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.slate600),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                if (price != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.successDark.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.indianRupee, size: 20, color: AppColors.successDark),
                        const SizedBox(width: 2),
                        Text(
                          price.toStringAsFixed(0),
                          style: const TextStyle(fontSize: 24, height: 1.0, fontWeight: FontWeight.w800, color: AppColors.successDark),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                if (action != null)
                  Expanded(
                    child: Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: waiting ? AppColors.slate100 : AppColors.successDark,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(action.$2, size: 20, color: waiting ? AppColors.slate600 : Colors.white),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                action.$1,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: waiting ? AppColors.slate600 : Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
