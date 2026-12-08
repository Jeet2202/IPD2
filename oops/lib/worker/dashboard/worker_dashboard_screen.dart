import '../../utils/extensions.dart';
import '../../widgets/ally_logo.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/routes/app_routes.dart';
import '../../models/worker_dashboard_model.dart';
import '../../services/worker_dashboard_service.dart';
import '../../widgets/notification_bell.dart';
import '../../l10n/app_translations.dart';
import '../../widgets/language_selector_widget.dart';
import '../../widgets/worker_voice_big_button.dart';
import '../applications/worker_applications_screen.dart';
import '../marketplace/widgets/marketplace_booking_card.dart';
import '../marketplace/widgets/marketplace_booking_detail_modal.dart';
import '../widgets/worker_bottom_navigation_bar.dart';
import '../../widgets/app_loader.dart';

class WorkerDashboardScreen extends StatefulWidget {
  final VoidCallback? onNavigateToMarketplace;

  const WorkerDashboardScreen({
    super.key,
    this.onNavigateToMarketplace,
  });

  @override
  State<WorkerDashboardScreen> createState() => _WorkerDashboardScreenState();
}

class _WorkerDashboardScreenState extends State<WorkerDashboardScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  WorkerDashboardData? _dashboardData;
  bool _isTogglingAvailability = false;
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _loadDashboardData(isSilent: true);
    });
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadDashboardData({bool isSilent = false}) async {
    if (!mounted) return;

    if (!isSilent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final data = await WorkerDashboardService.instance.fetchDashboardData();
      if (!mounted) return;

      setState(() {
        _dashboardData = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _handleAvailabilityToggle(bool value) async {
    if (_dashboardData == null || _isTogglingAvailability) return;

    final targetStatus = value ? 'available' : 'offline';

    setState(() {
      _isTogglingAvailability = true;
    });

    try {
      await WorkerDashboardService.instance.updateAvailability(targetStatus);
      if (!mounted) return;

      await _loadDashboardData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update availability: ${e.toString()}'),
          backgroundColor: AppColors.errorDark,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isTogglingAvailability = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 16),
            const AllyLogo(size: 30),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'partner'.tr(context).humanized,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Image.asset('assets/icons/fluent/globe_with_meridians.png', width: 32, height: 32),
            tooltip: 'Select Language',
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
          const NotificationBell(imageAsset: 'assets/icons/fluent/bell.png', iconSize: 32),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _loadDashboardData,
          child: _buildBody(),
        ),
      ),
      bottomNavigationBar: const WorkerBottomNavigationBar(currentIndex: 0),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const AppLoader();
    }

    if (_errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.25),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(LucideIcons.cloudOff, size: 52, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(
                    'failed_to_load_dashboard'.tr(context),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: AppColors.slate500),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _loadDashboardData,
                    icon: const Icon(LucideIcons.refreshCw, size: 18),
                    label: Text('retry_loading'.tr(context)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final data = _dashboardData!;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Welcome Banner
          _buildHeaderWelcome(data),

          const SizedBox(height: 16),

          // Listen card: audio summary for workers who prefer not to read
          WorkerVoiceBigButton(
            screenName: 'dashboard',
            getScreenData: () => {
              'worker_name': _dashboardData?.workerName ?? '',
              'availability': _dashboardData?.availability ?? 'unknown',
              'is_available': _dashboardData?.isAvailable ?? false,
              'available_jobs': _dashboardData?.stats.availableJobs ?? 0,
              'active_applications': _dashboardData?.stats.activeApplications ?? 0,
              'recommended_jobs': _dashboardData?.stats.recommendedJobs ?? 0,
              'profile_completed': _dashboardData?.profileCompleted ?? false,
            },
          ),

          const SizedBox(height: 16),

          // Section 1: Availability Card
          _buildAvailabilityCard(data),

          const SizedBox(height: 20),

          // Section 2: Marketplace Statistics Grid
          _buildStatisticsSection(data),

          const SizedBox(height: 24),

          // Section 3: Recommended Jobs Section
          _buildRecommendedJobsSection(data),

          const SizedBox(height: 24),

          // Section 4: My Applications Summary Card
          _buildApplicationsSummaryCard(data),

          const SizedBox(height: 24),

          // Section 5: Marketplace Preview Section
          _buildMarketplacePreviewSection(data),

          const SizedBox(height: 28),
        ],
      ),
    );
  }

  Widget _buildHeaderWelcome(WorkerDashboardData data) {
    return Text(
      '${'hello_worker'.tr(context)}, ${data.workerName}',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 26,
        height: 1.15,
        fontWeight: FontWeight.w800,
        color: AppColors.slate900,
        letterSpacing: -0.4,
      ),
    );
  }

  Widget _buildAvailabilityCard(WorkerDashboardData data) {
    final isAvailable = data.isAvailable;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            child: Image.asset(
              isAvailable ? 'assets/icons/fluent/check_mark_button.png' : 'assets/icons/fluent/cross_mark.png',
              width: 48,
              height: 48,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                      isAvailable ? 'available_for_jobs'.tr(context) : 'offline_unavailable'.tr(context),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: isAvailable ? AppColors.successDark : const Color(0xFF9F1239),
                      ),
                    ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${'working_radius'.tr(context)}: ${data.workingRadiusKm.toStringAsFixed(0)} km',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slate500,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isAvailable,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.successDark,
            onChanged: _isTogglingAvailability ? null : _handleAvailabilityToggle,
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection(WorkerDashboardData data) {
    // Plain numbers with thin dividers instead of three boxed cards.
    Widget stat(String title, int value, String asset) {
      final words = title.split(' ').where((w) => w.isNotEmpty).toList();
      return Expanded(
        child: Column(
          children: [
            Image.asset(asset, width: 44, height: 44),
            const SizedBox(height: 6),
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 34,
                height: 1.0,
                fontWeight: FontWeight.w800,
                color: AppColors.slate900,
              ),
            ),
            const SizedBox(height: 6),
            for (final w in words)
              SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    w,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    const divider = SizedBox(
      height: 80,
      child: VerticalDivider(width: 1, color: AppColors.slate200),
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          stat('available_jobs'.tr(context), data.stats.availableJobs, 'assets/icons/fluent/briefcase.png'),
          divider,
          stat('recommended'.tr(context), data.stats.recommendedJobs, 'assets/icons/fluent/star.png'),
          divider,
          stat('applications'.tr(context), data.stats.activeApplications, 'assets/icons/fluent/spiral_notepad.png'),
        ],
      ),
    );
  }

  Widget _buildRecommendedJobsSection(WorkerDashboardData data) {
    final jobs = data.recommendedJobs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Image.asset('assets/icons/fluent/briefcase.png', width: 30, height: 30),
            const SizedBox(width: 8),
            Text(
              'recommended_for_you'.tr(context),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.slate900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (jobs.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slate200),
            ),
            child: Text(
              'no_recommended_jobs'.tr(context),
              style: const TextStyle(fontSize: 13, color: AppColors.slate500),
            ),
          )
        else
          Column(
            children: jobs.asMap().entries.map((e) {
              return MarketplaceBookingCard(
                booking: e.value,
                variant: e.key,
                onTap: () => MarketplaceBookingDetailModal.show(context, e.value.id),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildApplicationsSummaryCard(WorkerDashboardData data) {
    final appSummary = data.applicationsSummary;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(LucideIcons.clipboardList, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'my_applications'.tr(context),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slate900,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (ctx) => const WorkerApplicationsScreen(),
                    ),
                  );
                },
                child: Text('view_all'.tr(context)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildAppCountTile('total'.tr(context), appSummary.total, AppColors.primaryLight),
              _buildAppCountTile('pending'.tr(context), appSummary.pending, AppColors.warningDark),
              _buildAppCountTile('accepted'.tr(context), appSummary.accepted, AppColors.successDark),
              _buildAppCountTile('rejected'.tr(context), appSummary.rejected, AppColors.errorDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppCountTile(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.slate500,
          ),
        ),
      ],
    );
  }

  Widget _buildMarketplacePreviewSection(WorkerDashboardData data) {
    final jobs = data.recentJobs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'latest_marketplace_jobs'.tr(context),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.slate900,
              ),
            ),
            TextButton(
              onPressed: () {
                if (widget.onNavigateToMarketplace != null) {
                  widget.onNavigateToMarketplace!();
                } else {
                  Navigator.pushNamed(context, AppRoutes.workerMarketplace);
                }
              },
              child: Text('view_all_jobs'.tr(context)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (jobs.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.slate200),
            ),
            child: Text(
              'no_marketplace_jobs'.tr(context),
              style: const TextStyle(fontSize: 13, color: AppColors.slate500),
            ),
          )
        else
          Column(
            children: jobs.asMap().entries.map((e) {
              return MarketplaceBookingCard(
                booking: e.value,
                variant: e.key,
                onTap: () => MarketplaceBookingDetailModal.show(context, e.value.id),
              );
            }).toList(),
          ),
      ],
    );
  }
}
