// File: lib/worker/jobs/incoming_jobs/incoming_jobs_screen.dart

import '../../../utils/extensions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../models/marketplace_booking_model.dart';
import '../../../services/api_service.dart';
import '../../../services/marketplace_service.dart';
import '../../../l10n/app_translations.dart';
import '../../../widgets/language_selector_widget.dart';
import '../../widgets/worker_bottom_navigation_bar.dart';
import '../../../widgets/app_loader.dart';

class WorkerIncomingJobsScreen extends StatefulWidget {
  const WorkerIncomingJobsScreen({super.key});

  @override
  State<WorkerIncomingJobsScreen> createState() =>
      _WorkerIncomingJobsScreenState();
}

class _WorkerIncomingJobsScreenState extends State<WorkerIncomingJobsScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';
  final List<String> _filters = ['All', 'Nearby', 'High Paying', 'Inspection', 'Scheduled'];

  bool _isLoading = false;
  String? _errorMessage;
  List<MarketplaceBookingItem> _jobs = [];

  @override
  void initState() {
    super.initState();
    _fetchJobs();
  }

  String? _sortByParam() {
    switch (_selectedFilter) {
      case 'Nearby':
        return 'recommended'; // Recommendation engine sorts by distance
      case 'High Paying':
        return 'price_desc';
      default:
        return 'newest';
    }
  }

  String? _bookingTypeParam() {
    if (_selectedFilter == 'Inspection') return 'inspection_request';
    return null;
  }

  Future<void> _fetchJobs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final result = await MarketplaceService.instance.fetchMarketplaceBookings(
        query: _searchQuery.isNotEmpty ? _searchQuery : null,
        sortBy: _sortByParam() ?? 'newest',
        bookingType: _bookingTypeParam(),
        pageSize: 30,
      );
      if (!mounted) return;
      setState(() {
        _jobs = result.items;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'failed_to_load_jobs'.tr(context);
        _isLoading = false;
      });
    }
  }

  Future<void> _applyForJob(MarketplaceBookingItem job) async {
    try {
      await ApiService.instance.post(
        '/worker/marketplace/${job.id}/apply',
        {},
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${'applied_for_prefix'.tr(context)}${job.serviceName}${'applied_successfully_suffix'.tr(context)}'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _fetchJobs(); // Refresh to update hasApplied
    } on ApiException catch (e) {
      if (!mounted) return;
      String errorMsg = e.message;
      if (e.message.contains('SCHEDULING_CONFLICT')) {
        errorMsg = 'You already have an active or pending job on this date and time. '
            'Wait for your existing application to be rejected before applying here.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColors.errorDark,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Color _badgeColor(MarketplaceBookingItem job) {
    if (job.isInspection) return AppColors.violet500;
    final price = job.estimatedPrice ?? 0;
    if (price > 1000) return AppColors.success;
    final dist = job.distanceKm ?? 99;
    if (dist < 3) return AppColors.primary;
    return AppColors.slate500;
  }

  String _badgeLabel(MarketplaceBookingItem job) {
    if (job.isInspection) return 'inspection'.tr(context);
    final price = job.estimatedPrice ?? 0;
    if (price > 1000) return 'high_paying_filter'.tr(context);
    final dist = job.distanceKm ?? 99;
    if (dist < 3) return 'nearby_filter'.tr(context);
    return 'standard'.tr(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, '/worker/dashboard');
            }
          },
        ),
        title: Text(
          'incoming_jobs'.tr(context),
          style: const TextStyle(color: AppColors.slate900, fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.globe, color: AppColors.primary),
            tooltip: 'Select Language',
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
          IconButton(
            icon: const Icon(LucideIcons.refreshCw, color: AppColors.primary),
            onPressed: _fetchJobs,
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchJobs,
          color: AppColors.primary,
          child: Column(
            children: [
              // ── Search Bar ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: TextField(
                  onChanged: (val) {
                    _searchQuery = val;
                    if (val.isEmpty || val.length > 2) _fetchJobs();
                  },
                  decoration: InputDecoration(
                    hintText: 'search_by_service_type'.tr(context),
                    hintStyle: const TextStyle(color: AppColors.slate400, fontSize: 14),
                    prefixIcon: const Icon(LucideIcons.search, color: AppColors.slate500),
                    filled: true,
                    fillColor: AppColors.slate50,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.slate200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                    ),
                  ),
                ),
              ),

              // ── Filter Chips ───────────────────────────────────────────
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _filters.length,
                  itemBuilder: (ctx, idx) {
                    final filter = _filters[idx];
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: FilterChip(
                        label: Text(
                          filter == 'All' ? 'all_filter'.tr(context) :
                          filter == 'Nearby' ? 'nearby_filter'.tr(context) :
                          filter == 'High Paying' ? 'high_paying_filter'.tr(context) :
                          filter == 'Inspection' ? 'inspection'.tr(context) :
                          filter == 'Scheduled' ? 'scheduled'.tr(context) : filter,
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.primarySurface,
                        backgroundColor: AppColors.slate50,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? AppColors.primary : AppColors.slate600,
                        ),
                        side: BorderSide(
                          color: isSelected ? AppColors.primary : AppColors.slate200,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        onSelected: (_) {
                          setState(() => _selectedFilter = filter);
                          _fetchJobs();
                        },
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // ── Content ────────────────────────────────────────────────
              Expanded(
                child: _buildContent(),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const WorkerBottomNavigationBar(currentIndex: 1),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const AppLoader();
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.cloudOff, size: 56, color: AppColors.slate400),
              const SizedBox(height: 16),
              Text(_errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.slate500)),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _fetchJobs,
                icon: const Icon(LucideIcons.refreshCw),
                label: Text('retry'.tr(context)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_jobs.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        children: [
          const SizedBox(height: 80),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(color: AppColors.primarySurface, shape: BoxShape.circle),
                    child: const Icon(LucideIcons.briefcase, size: 48, color: AppColors.primary),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'no_jobs_available'.tr(context),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'no_open_job_requests'.tr(context),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: AppColors.slate500, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      itemCount: _jobs.length,
      itemBuilder: (ctx, idx) => _buildJobCard(_jobs[idx]),
    );
  }

  Widget _buildJobCard(MarketplaceBookingItem job) {
    final badgeColor = _badgeColor(job);
    final badgeLabel = _badgeLabel(job);
    final distText = job.distanceKm != null ? '${job.distanceKm!.toStringAsFixed(1)} km' : '--';
    final priceText = job.estimatedPrice != null ? '₹${job.estimatedPrice!.toStringAsFixed(0)}' : '₹${job.baseMarketPrice.toStringAsFixed(0)}';
    final timeText = job.scheduledDate != null
        ? '${job.scheduledDate!.prettyDate}${job.scheduledTime != null ? ' • ${job.scheduledTime}' : ''}'
        : 'ASAP';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: job.hasApplied ? AppColors.success.withValues(alpha: 0.4) : AppColors.slate100,
          width: job.hasApplied ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: Badge + Distance + Applied ──────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(badgeLabel, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: badgeColor)),
                  ),
                  if (job.hasApplied) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.successSurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('applied'.tr(context), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.emerald800)),
                    ),
                  ],
                ],
              ),
              Row(
                children: [
                  const Icon(LucideIcons.navigation, size: 14, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(distText, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── Service name ─────────────────────────────────────────────
          Text(
            job.serviceName,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900, letterSpacing: -0.4),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(LucideIcons.mapPin, size: 15, color: AppColors.slate500),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  job.address.approximateLocation,
                  style: const TextStyle(fontSize: 12, color: AppColors.slate500),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // ── Earnings & Time ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.slate50, borderRadius: BorderRadius.circular(12)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('est_earnings'.tr(context), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.slate500)),
                      const SizedBox(height: 2),
                      Text(priceText, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.success)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('scheduled'.tr(context), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.slate500)),
                      const SizedBox(height: 2),
                      Text(timeText, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.slate900), overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // ── Action Buttons ───────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/worker/jobs/details', arguments: {'booking_id': job.id});
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.slate300, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('view_details'.tr(context), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.slate600)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: job.hasApplied ? null : () => _applyForJob(job),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: job.hasApplied ? AppColors.success : AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.success,
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    job.hasApplied ? 'applied_check'.tr(context) : 'apply_now'.tr(context),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
