import 'package:oops/widgets/lucide_3d.dart';
// File: lib/worker/marketplace/marketplace_screen.dart

import '../../utils/extensions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../../app/routes/app_routes.dart';
import '../../models/marketplace_booking_model.dart';
import '../../services/auth_service.dart';
import '../../services/location_service.dart';
import '../../services/marketplace_service.dart';
import '../../utils/token_storage.dart';
import '../../l10n/app_translations.dart';
import '../../widgets/language_selector_widget.dart';
import '../../widgets/worker_voice_summary_button.dart';
import '../widgets/worker_bottom_navigation_bar.dart';
import 'widgets/marketplace_booking_card.dart';
import 'widgets/marketplace_booking_detail_modal.dart';
import 'widgets/marketplace_filter_bottom_sheet.dart';
import '../../widgets/app_loader.dart';

class WorkerMarketplaceScreen extends StatefulWidget {
  const WorkerMarketplaceScreen({super.key});

  @override
  State<WorkerMarketplaceScreen> createState() => _WorkerMarketplaceScreenState();
}

class _WorkerMarketplaceScreenState extends State<WorkerMarketplaceScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;
  Timer? _autoRefreshTimer;

  bool _isLoading = true;
  String? _errorMessage;
  List<MarketplaceBookingItem> _bookings = [];
  int _totalBookings = 0;

  // Worker Profile & Location State
  bool _isLocationUpdating = false;
  bool _isLocationDenied = false;
  DateTime? _lastLocationUpdatedAt;
  List<String> _workerSkills = [];
  double _workerWorkingRadiusKm = 10.0;
  bool _isWorkerProfileLoaded = false;
  bool _isVerified = true;

  // Filter & Sort State
  MarketplaceFilterData _filterData = MarketplaceFilterData();
  String _selectedSort = 'recommended'; // recommended, newest, oldest, price_high, price_low

  @override
  void initState() {
    super.initState();
    _initializeMarketplace();
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _loadMarketplaceBookings(isSilent: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  bool get _isLocationStale {
    if (_lastLocationUpdatedAt == null) return true;
    return DateTime.now().difference(_lastLocationUpdatedAt!).inHours >= 2;
  }

  Future<void> _initializeMarketplace() async {
    try {
      final profile = await AuthService.instance.fetchWorkerProfile();
      if (profile.isNotEmpty) {
        final data = profile['data'] as Map<String, dynamic>? ?? profile;
        _isVerified = data['is_verified'] == true;
        final rawSkills = data['skills'] as List?;
        _workerSkills = rawSkills?.map((s) => s.toString()).toList() ?? [];
        _workerWorkingRadiusKm = (data['working_radius_km'] as num?)?.toDouble() ?? 10.0;
        final locUpdatedStr = data['current_location_updated_at'] as String?;
        if (locUpdatedStr != null) {
          _lastLocationUpdatedAt = DateTime.tryParse(locUpdatedStr);
        }
      }
      _isWorkerProfileLoaded = true;
    } catch (e) {
      debugPrint('Failed to load worker profile in marketplace: $e');
    }

    await _updateWorkerLocation();
    await _loadMarketplaceBookings();
  }

  Future<void> _updateWorkerLocation({bool showToast = false}) async {
    if (_isLocationUpdating) return;
    setState(() {
      _isLocationUpdating = true;
    });

    try {
      final status = await LocationService.instance.checkPermission();
      if (status == LocationPermissionStatus.denied || status == LocationPermissionStatus.permanentlyDenied) {
        final granted = await LocationService.instance.requestPermission();
        if (!granted) {
          if (mounted) {
            setState(() {
              _isLocationDenied = true;
              _isLocationUpdating = false;
            });
          }
          return;
        }
      }

      final location = await LocationService.instance.getCurrentLocation();
      await AuthService.instance.updateWorkerLocation(location.latitude, location.longitude);

      if (mounted) {
        setState(() {
          _isLocationDenied = false;
          _lastLocationUpdatedAt = DateTime.now();
          _isLocationUpdating = false;
        });
        if (showToast) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location updated successfully! Market dispatches refreshed.'),
              backgroundColor: AppColors.green600,
              duration: Duration(seconds: 2),
            ),
          );
        }
        _loadMarketplaceBookings(isSilent: true);
      }
    } catch (e) {
      debugPrint('Location update failed: $e');
      if (mounted) {
        setState(() {
          _isLocationUpdating = false;
        });
        final msg = e is LocationException
            ? e.message
            : 'Could not update your location. Please check GPS and internet, then try again.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: AppColors.errorDark,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _handleRefresh() async {
    await _updateWorkerLocation();
    await _loadMarketplaceBookings();
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _loadMarketplaceBookings();
    });
  }

  Future<void> _loadMarketplaceBookings({bool isSilent = false}) async {
    if (!mounted) return;

    if (!isSilent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final result = await MarketplaceService.instance.fetchMarketplaceBookings(
        query: _searchController.text,
        bookingType: _filterData.bookingType,
        scheduledDate: _filterData.scheduledDate,
        minPrice: _filterData.minPrice,
        maxPrice: _filterData.maxPrice,
        sortBy: _selectedSort,
        page: 1,
        pageSize: 50,
      );

      if (!mounted) return;

      setState(() {
        _bookings = result.items;
        _totalBookings = result.total;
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

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _filterData = MarketplaceFilterData();
      _selectedSort = 'recommended';
    });
    _loadMarketplaceBookings();
  }

  Future<void> _openFilterBottomSheet() async {
    final result = await MarketplaceFilterBottomSheet.show(context, _filterData);
    if (result != null) {
      setState(() {
        _filterData = result;
      });
      _loadMarketplaceBookings();
    }
  }

  Widget _buildStaleLocationBanner() {
    if (_isLocationDenied || !_isLocationStale) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      color: AppColors.warningSurface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          const Icon(LucideIcons.triangleAlert, size: 20, color: AppColors.warningDark),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _lastLocationUpdatedAt == null
                  ? 'Location update required to view nearby job dispatches.'
                  : 'Your location was last updated over 2 hours ago.',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.amber800),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _isLocationUpdating ? null : () => _updateWorkerLocation(showToast: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warningDark,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: _isLocationUpdating
                ? const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Update', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationRequiredBanner() {
    if (_isVerified) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      color: AppColors.red50,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(LucideIcons.shield, size: 22, color: AppColors.errorDark),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'verification_required'.tr(context),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.red800),
                ),
                const SizedBox(height: 2),
                Text(
                  'verification_required_desc'.tr(context),
                  style: const TextStyle(fontSize: 11, color: AppColors.red700),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () async {
              await Navigator.pushNamed(context, '/worker/verification/kyc');
              _initializeMarketplace();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorDark,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              'verify_now'.tr(context),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasActiveFilters =
        _filterData.hasActiveFilters || _searchController.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'job_marketplace'.tr(context),
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate900,
                ),
              ),
            ),
            Text(
              '$_totalBookings ${'open_bookings_available'.tr(context)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.slate500,
              ),
            ),
          ],
        ),
        actions: [
          WorkerVoiceSummaryButton(
            screenName: 'marketplace',
            getScreenData: () => {
              'total_open_jobs': _totalBookings,
              'showing_jobs': _bookings.length,
              'recommended_count':
                  _bookings.where((b) => b.isRecommended).length,
              'sort_by': _selectedSort,
              'has_active_filters': _filterData.hasActiveFilters,
              if (_bookings.isNotEmpty) ...{
                'top_job_service': _bookings.first.serviceName,
                'top_job_price': _bookings.first.estimatedPrice,
              },
            },
          ),
          IconButton(
            icon: Lucide3D.asset('assets/icons/doodle/globe_with_meridians.png', width: 30, height: 30),
            tooltip: 'Select Language',
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
          IconButton(
            icon: const Icon(LucideIcons.refreshCw, color: AppColors.slate500),
            onPressed: _handleRefresh,
            tooltip: 'Refresh Marketplace',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildVerificationRequiredBanner(),
            _buildStaleLocationBanner(),

            // Search Bar & Filter/Sort Controls
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Search Input Field
                      Expanded(
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.slate50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.slate200),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              hintText: 'search_marketplace_hint'.tr(context),
                              hintStyle: const TextStyle(
                                fontSize: 13,
                                color: AppColors.slate400,
                              ),
                              prefixIcon: const Icon(
                                LucideIcons.search,
                                color: AppColors.slate500,
                                size: 20,
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(LucideIcons.x,
                                          size: 18, color: AppColors.slate500),
                                      onPressed: () {
                                        _searchController.clear();
                                        _loadMarketplaceBookings();
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              errorBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              filled: false,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Filter Bottom Sheet Button
                      GestureDetector(
                        onTap: _openFilterBottomSheet,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: _filterData.hasActiveFilters
                                ? AppColors.primarySurface
                                : AppColors.slate50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _filterData.hasActiveFilters
                                  ? AppColors.primary
                                  : AppColors.slate200,
                            ),
                          ),
                          child: Icon(
                            LucideIcons.slidersHorizontal,
                            color: _filterData.hasActiveFilters
                                ? AppColors.primary
                                : AppColors.slate500,
                            size: 20,
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Sort Menu Dropdown
                      PopupMenuButton<String>(
                        initialValue: _selectedSort,
                        onSelected: (val) {
                          if (_selectedSort != val) {
                            setState(() {
                              _selectedSort = val;
                            });
                            _loadMarketplaceBookings();
                          }
                        },
                        itemBuilder: (ctx) => [
                          PopupMenuItem(
                            value: 'recommended',
                            child: Row(
                              children: [
                                const Icon(Icons.star_rounded, size: 16, color: AppColors.warningDark),
                                const SizedBox(width: 8),
                                Text('recommended_for_you'.tr(context)),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'newest',
                            child: Text('newest_first'.tr(context)),
                          ),
                          PopupMenuItem(
                            value: 'oldest',
                            child: Text('oldest_first'.tr(context)),
                          ),
                          PopupMenuItem(
                            value: 'price_high',
                            child: Text('highest_price'.tr(context)),
                          ),
                          PopupMenuItem(
                            value: 'price_low',
                            child: Text('lowest_price'.tr(context)),
                          ),
                        ],
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: _selectedSort == 'recommended'
                                ? AppColors.warningSurface
                                : AppColors.slate50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedSort == 'recommended'
                                  ? AppColors.amber200
                                  : AppColors.slate200,
                            ),
                          ),
                          child: Icon(
                            _selectedSort == 'recommended'
                                ? Icons.star_rounded
                                : LucideIcons.arrowUpDown,
                            color: _selectedSort == 'recommended'
                                ? AppColors.warningDark
                                : AppColors.slate500,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Active Filter Badges Row
                  if (hasActiveFilters) ...[
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (_searchController.text.isNotEmpty)
                            _buildActiveBadge(
                              'Query: "${_searchController.text}"',
                              () {
                                _searchController.clear();
                                _loadMarketplaceBookings();
                              },
                            ),
                          if (_filterData.bookingType != null)
                            _buildActiveBadge(
                              _filterData.bookingType == 'inspection_request'
                                  ? 'inspection_visit'.tr(context)
                                  : 'standard'.tr(context),
                              () {
                                setState(() {
                                  _filterData = _filterData.copyWith(clearType: true);
                                });
                                _loadMarketplaceBookings();
                              },
                            ),
                          if (_filterData.scheduledDate != null)
                            _buildActiveBadge(
                              'Date: ${_filterData.scheduledDate?.prettyDate}',
                              () {
                                setState(() {
                                  _filterData = _filterData.copyWith(clearDate: true);
                                });
                                _loadMarketplaceBookings();
                              },
                            ),
                          if (_filterData.minPrice != null ||
                              _filterData.maxPrice != null)
                            _buildActiveBadge(
                              'Price: ₹${_filterData.minPrice?.toStringAsFixed(0) ?? '0'} - ₹${_filterData.maxPrice?.toStringAsFixed(0) ?? 'Max'}',
                              () {
                                setState(() {
                                  _filterData = _filterData.copyWith(clearPrice: true);
                                });
                                _loadMarketplaceBookings();
                              },
                            ),
                          TextButton(
                            onPressed: _clearAllFilters,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            child: Text(
                              'clear_all'.tr(context),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const Divider(height: 1, color: AppColors.slate100),

            // Content Body
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _handleRefresh,
                child: _buildBodyContent(hasActiveFilters),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const WorkerBottomNavigationBar(currentIndex: 1),
    );
  }

  Widget _buildActiveBadge(String label, VoidCallback onRemove) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(LucideIcons.x, size: 14, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyContent(bool hasActiveFilters) {
    if (_isLoading) {
      return const AppLoader();
    }

    if (_errorMessage != null) {
      final bool isAuthError = _errorMessage!.contains('401') ||
          _errorMessage!.contains('INVALID_TOKEN') ||
          _errorMessage!.contains('signature validation failed');

      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.18),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isAuthError ? LucideIcons.clock : LucideIcons.wifiOff,
                    size: 52,
                    color: isAuthError ? AppColors.error : AppColors.slate400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isAuthError ? 'Session Expired' : 'Connection Error',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isAuthError
                        ? 'Your authentication token is invalid or has expired. Please log in again.'
                        : _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: AppColors.slate500),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (isAuthError) {
                        TokenStorage.clear();
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          AppRoutes.workerLogin,
                          (route) => false,
                        );
                      } else {
                        _handleRefresh();
                      }
                    },
                    icon: Icon(isAuthError ? LucideIcons.logIn : LucideIcons.refreshCw, size: 18),
                    label: Text(isAuthError ? 'Log In Again' : 'Try Again'),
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

    // 1. Check Location Denied State
    if (_isLocationDenied) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.15),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: AppColors.red50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.mapPinOff,
                      size: 44,
                      color: AppColors.error,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Location Access Required',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Device location access is required to find jobs within your saved service radius (${_workerWorkingRadiusKm.toStringAsFixed(0)} km).',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.slate500,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => LocationService.instance.openAppSettings(),
                    icon: const Icon(LucideIcons.settings, size: 18),
                    label: const Text('Enable Location in Settings'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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

    // 2. Check Empty Worker Skills State
    if (_isWorkerProfileLoaded && _workerSkills.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.15),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: AppColors.warningSurface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.wrench,
                      size: 44,
                      color: AppColors.warningDark,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'No Service Skills Assigned',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add at least one service category skill (e.g. electrical, plumbing) in your profile to view matching job dispatches.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.slate500,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.workerEditProfile),
                    icon: const Icon(LucideIcons.circlePlus, size: 18),
                    label: const Text('Add Service Skills'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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

    if (_bookings.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.18),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: AppColors.slate100,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.searchX,
                      size: 44,
                      color: AppColors.slate500,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    hasActiveFilters
                        ? 'no_matching_jobs'.tr(context)
                        : 'No matching jobs in your area',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    hasActiveFilters
                        ? 'no_matching_jobs_desc'.tr(context)
                        : 'No active job dispatches matching your skills within your ${_workerWorkingRadiusKm.toStringAsFixed(0)} km radius right now.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.slate500,
                      height: 1.4,
                    ),
                  ),
                  if (hasActiveFilters) ...[
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: _clearAllFilters,
                      icon: const Icon(LucideIcons.filterX, size: 16),
                      label: Text('clear_all_filters'.tr(context)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primaryBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      );
    }

    final recommendedJobs = _bookings.where((b) => b.isRecommended).toList();
    final otherJobs = _bookings.where((b) => !b.isRecommended).toList();

    // Render with section headers when recommended jobs exist
    if (_selectedSort == 'recommended' && recommendedJobs.isNotEmpty && otherJobs.isNotEmpty) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          _buildSectionHeader('recommended_for_you'.tr(context), Icons.star_rounded, AppColors.warningDark),
          ...recommendedJobs.asMap().entries.map((e) => MarketplaceBookingCard(
                booking: e.value,
                variant: e.key,
                onTap: () => MarketplaceBookingDetailModal.show(context, e.value.id),
              )),
          const SizedBox(height: 12),
          _buildSectionHeader('other_available_jobs'.tr(context), LucideIcons.briefcase, AppColors.slate500),
          ...otherJobs.asMap().entries.map((e) => MarketplaceBookingCard(
                booking: e.value,
                variant: recommendedJobs.length + e.key,
                onTap: () => MarketplaceBookingDetailModal.show(context, e.value.id),
              )),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: _bookings.length,
      itemBuilder: (context, index) {
        final booking = _bookings[index];
        return MarketplaceBookingCard(
          booking: booking,
          variant: index,
          onTap: () => MarketplaceBookingDetailModal.show(context, booking.id),
        );
      },
    );
  }
}
