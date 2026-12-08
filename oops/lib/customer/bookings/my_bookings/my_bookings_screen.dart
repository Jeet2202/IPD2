import '../../../shared/navigation/bottom_nav_bar.dart';
import '../../../utils/extensions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../models/booking_model.dart';
import '../../../models/service_model.dart';
import '../../../services/api_service.dart';
import '../../../services/booking_service.dart';
import '../../../services/job_application_service.dart';
import '../../../l10n/app_translations.dart';
import '../../../widgets/language_selector_widget.dart';
import '../../../widgets/app_loader.dart';
import '../../../widgets/nearby_search_loader.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final BookingService _bookingService = BookingService.instance;

  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Pending', 'Assigned', 'In Progress', 'Work Completed', 'Completed', 'Cancelled'];

  bool _isLoading = true;
  String? _errorMessage;
  List<BookingModel> _allBookings = [];
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabSelection);
    _fetchBookings();
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _fetchBookings(isSilent: true);
    });
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _tabController.removeListener(_handleTabSelection);
    _tabController.dispose();
    super.dispose();
  }

  String? _mapFilterToStatusParam(String filter) {
    switch (filter) {
      case 'Pending':
        return 'pending';
      case 'Assigned':
        return 'assigned';
      case 'In Progress':
        return 'in_progress';
      case 'Work Completed':
        return 'work_completed';
      case 'Completed':
        return 'completed';
      case 'Cancelled':
        return 'cancelled';
      default:
        return null;
    }
  }

  Future<void> _fetchBookings({bool isSilent = false}) async {
    if (!isSilent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final statusParam = _mapFilterToStatusParam(_selectedFilter);
      final list = await _bookingService.fetchBookings(status: statusParam);
      if (!mounted) return;

      setState(() {
        _allBookings = list;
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
        _errorMessage = 'Failed to load bookings. Please check network connection.';
        _isLoading = false;
      });
    }
  }

  List<BookingModel> _getFilteredListForTab(int tabIndex) {
    if (tabIndex == 0) {
      // Direct Services
      return _allBookings.where((b) => b.bookingType != 'inspection_request').toList();
    } else {
      // Inspection Flow
      return _allBookings.where((b) => b.bookingType == 'inspection_request').toList();
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.warningDark; // Amber
      case 'assigned':
      case 'accepted':
        return AppColors.primary; // Blue
      case 'worker_en_route':
        return AppColors.aiAccent; // Indigo
      case 'arrived':
        return AppColors.violet500; // Purple
      case 'in_progress':
        return AppColors.aiDark; // Indigo
      case 'work_completed':
        return AppColors.teal600; // Teal
      case 'customer_confirmed':
      case 'completed':
        return AppColors.green600; // Green
      case 'cancelled':
        return AppColors.errorDark; // Red
      default:
        return AppColors.textSecondary;
    }
  }

  static String _prettyDate(String? d) {
    final dt = d == null ? null : DateTime.tryParse(d);
    if (dt == null) return d ?? 'ASAP';
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, AppRoutes.customerHome);
            }
          },
        ),
        title: Text('mybookings'.tr(context).tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(LucideIcons.globe, color: AppColors.primary),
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
          labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          tabs: [
            Tab(text: 'Direct Services'),
            Tab(text: 'Inspection Visits'),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── Filter Chips ───────────────────────────────────────────────
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 12),
            child: SizedBox(
              height: 38,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filters.length,
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.slate100,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                        color: isSelected ? Colors.white : AppColors.slate600,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedFilter = filter);
                        _fetchBookings();
                      },
                    ),
                  );
                },
              ),
            ),
          ),

          // ── Tab View Content ──────────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTabBody(0),
                _buildTabBody(1),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        onTap: (index) {
            if (index == 1) return;
            switch (index) {
              case 0:
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(context, AppRoutes.customerHome);
                }
                break;
              case 2:
                Navigator.pushReplacementNamed(context, AppRoutes.helpSupport);
                break;
              case 3:
                Navigator.pushReplacementNamed(context, AppRoutes.customerProfile);
                break;
            }
          },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // "Book New Service" FAB is exclusively for Custom Service Requests
          Navigator.pushNamed(
            context,
            AppRoutes.createBookingDetails,
            arguments: {'booking_type': 'custom_service'},
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: Icon(LucideIcons.plus),
        label: Text('book_new_service'.tr(context),
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }


  Widget _buildPredefinedServicesHeader() {
    final predefinedList = [
      const ServiceModel(
        id: '6a6f95d0281409423c4cce35',
        categoryId: 'cat_ac_repair',
        categorySlug: 'ac-repair',
        name: 'AC Service & Repair',
        basePrice: 499,
        durationDisplay: '45 mins',
        image: 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?auto=format&fit=crop&w=400&q=80',
      ),
      const ServiceModel(
        id: '6a6f95d0281409423c4cce1b',
        categoryId: 'cat_plumbing',
        categorySlug: 'plumbing',
        name: 'Plumbing Leakage Fix',
        basePrice: 299,
        durationDisplay: '30 mins',
        image: 'https://images.unsplash.com/photo-1585704032915-c3400ca199e7?auto=format&fit=crop&w=400&q=80',
      ),
      const ServiceModel(
        id: '6a6f95d0281409423c4cce16',
        categoryId: 'cat_electrical',
        categorySlug: 'electrical',
        name: 'Switchboard Repair',
        basePrice: 199,
        durationDisplay: '20 mins',
        image: 'https://images.unsplash.com/photo-1558494949-ef010cbdcc31?auto=format&fit=crop&w=400&q=80',
      ),
      const ServiceModel(
        id: '6a6f95d0281409423c4cce1a',
        categoryId: 'cat_plumbing',
        categorySlug: 'plumbing',
        name: 'Tap Replacement',
        basePrice: 249,
        durationDisplay: '25 mins',
        image: 'https://images.unsplash.com/photo-1507652313519-d4e9174996dd?auto=format&fit=crop&w=400&q=80',
      ),
    ];

    return Container(
      margin: EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('predefined_popular_services'.tr(context),
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.slate900),
              ),
              TextButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.customerCategories),
                child: Text('view_all'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
              ),
            ],
          ),
          SizedBox(height: 8),
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: predefinedList.length,
              itemBuilder: (context, idx) {
                final srv = predefinedList[idx];
                return GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      AppRoutes.createBookingDetails,
                      arguments: {
                        'service': srv,
                        'booking_type': 'normal_service',
                      },
                    );
                  },
                  child: Container(
                    width: 145,
                    margin: EdgeInsets.only(right: 12),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.slate200),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          srv.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.slate900),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '₹${srv.basePrice.toStringAsFixed(0)}',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
                            ),
                            Icon(LucideIcons.arrowRight, size: 16, color: AppColors.primary),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInspectionHeader() {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.problemDetails,
          arguments: {'booking_type': 'inspection_request'},
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 20),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.teal700,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: AppColors.black10, blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Icon(LucideIcons.shield, color: Colors.white, size: 32),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('unsure_what_is_broken'.tr(context), style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  SizedBox(height: 2),
                  Text('request_an_expert_technician_diagnostic'.tr(context), style: TextStyle(color: Colors.white70, fontSize: 11)),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBody(int tabIndex) {
    if (_isLoading) {
      return const AppLoader();
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.cloudOff, size: 56, color: AppColors.slate400),
              SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _fetchBookings,
                icon: Icon(LucideIcons.refreshCw),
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

    final bookings = _getFilteredListForTab(tabIndex);

    if (bookings.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchBookings,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
          child: Container(
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                tabIndex == 0 ? _buildPredefinedServicesHeader() : _buildInspectionHeader(),
                SizedBox(height: 30),
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(LucideIcons.calendar, size: 48, color: AppColors.primary),
                ),
                SizedBox(height: 20),
                Text(
                  tabIndex == 0 ? 'No Direct Service Bookings' : 'No Inspection Requests',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  _selectedFilter == 'All'
                      ? 'You have not placed any service bookings yet.'
                      : 'No bookings found with status "$_selectedFilter".',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13),
                ),
                if (tabIndex == 1) ...[
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    if (tabIndex == 1) {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.problemDetails,
                        arguments: {'booking_type': 'inspection_request'},
                      );
                    } else {
                      Navigator.pushNamed(context, AppRoutes.customerCategories);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tabIndex == 1 ? AppColors.teal700 : AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    tabIndex == 1 ? 'Request Inspection Visit' : 'Browse Predefined Services',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchBookings,
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        itemCount: bookings.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return tabIndex == 0 ? _buildPredefinedServicesHeader() : _buildInspectionHeader();
          }

          final b = bookings[index - 1];
          final statusColor = _getStatusColor(b.status);

          return Container(
            margin: EdgeInsets.only(bottom: 16),
            padding: EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.slate200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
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
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            b.bookingNumber,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: b.bookingType == 'inspection_request'
                                  ? AppColors.warningSurface
                                  : b.bookingType == 'custom_service'
                                      ? AppColors.orange50
                                      : AppColors.slate100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              b.bookingType == 'inspection_request'
                                  ? 'Inspection'
                                  : b.bookingType == 'custom_service'
                                      ? 'Custom'
                                      : 'Direct',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: b.bookingType == 'inspection_request'
                                    ? AppColors.warningDark
                                    : b.bookingType == 'custom_service'
                                        ? AppColors.orange600
                                        : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        b.isWorkCompleted
                            ? 'AWAITING CONFIRMATION'
                            : b.status.humanized,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  b.serviceSnapshot.name,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(LucideIcons.mapPin, size: 15, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${b.addressSnapshot.label} • ${b.addressSnapshot.city}',
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(LucideIcons.clock, size: 15, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${_prettyDate(b.scheduledDate)}${b.scheduledTime != null ? ' • ${b.scheduledTime}' : ''}',
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                if (b.isWorkCompleted) ...[
                  SizedBox(height: 10),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.green50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.green300),
                    ),
                    child: Row(
                      children: [
                        Icon(LucideIcons.badgeCheck, size: 16, color: AppColors.teal600),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text('work_completed_by_worker_tap'.tr(context),
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.teal800),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // ── Applicant count badge (only for PENDING marketplace bookings) ──
                if (b.isPending && b.applicantCount > 0) ...[
                  SizedBox(height: 8),
                  InkWell(
                    onTap: () => _showApplicantsModal(context, b.id),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.primaryBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(LucideIcons.users, size: 15, color: AppColors.primary),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              b.applicantCount == 1
                                  ? 'bk_applied_one'.tr(context)
                                  : 'bk_applied_many'.tr(context).replaceAll('{n}', '${b.applicantCount}'),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryDark),
                            ),
                          ),
                          Icon(LucideIcons.chevronRight, size: 12, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                ],
                if (b.isPending && b.applicantCount == 0) ...[
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.amber50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.amber200),
                    ),
                    child: Row(
                      children: [
                        const NearbySearchLoader(size: 22, compact: true, color: AppColors.warningDark),
                        SizedBox(width: 8),
                        Text('looking_for_available_workers_nearby'.tr(context),
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.amber800),
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(height: 14),
                Divider(color: AppColors.slate100, height: 1),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Expanded so the price/label shrinks instead of pushing the
                    // buttons off the right edge on 360-411 dp phones.
                    Expanded(
                      child: (b.estimatedPrice ?? 0) > 0
                          ? Text(
                              '₹${b.estimatedPrice!.toStringAsFixed(0)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary),
                            )
                          : Text(
                              'quote_pending'.tr(context),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                            ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if ((b.status.toLowerCase() == 'pending' || b.status.toLowerCase() == 'requested') && b.workerId == null)
                          Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final result = await Navigator.pushNamed(
                                  context,
                                  AppRoutes.cancelBooking,
                                  arguments: {'booking_id': b.id},
                                );
                                if (result == true) {
                                  _fetchBookings();
                                }
                              },
                              icon: const Icon(LucideIcons.trash2, size: 16, color: AppColors.error),
                              label: Text('cancel'.tr(context), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.error)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.red300),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                              ),
                            ),
                          ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.bookingDetails,
                              arguments: {'booking': b, 'booking_id': b.id},
                            ).then((_) => _fetchBookings());
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: b.isWorkCompleted ? AppColors.teal600 : AppColors.primarySurface,
                            foregroundColor: b.isWorkCompleted ? Colors.white : AppColors.primary,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            b.isWorkCompleted ? 'Confirm Work' : 'view_details'.tr(context),
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showApplicantsModal(BuildContext context, String bookingId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return _CustomerApplicantsModal(
          bookingId: bookingId,
          onAccepted: () {
            _fetchBookings(isSilent: true);
          },
        );
      },
    );
  }
}

class _CustomerApplicantsModal extends StatefulWidget {
  final String bookingId;
  final VoidCallback onAccepted;

  const _CustomerApplicantsModal({
    required this.bookingId,
    required this.onAccepted,
  });

  @override
  State<_CustomerApplicantsModal> createState() => _CustomerApplicantsModalState();
}

class _CustomerApplicantsModalState extends State<_CustomerApplicantsModal> {
  bool _loading = true;
  String? _error;
  List<dynamic> _applicants = [];
  String? _acceptingAppId;

  @override
  void initState() {
    super.initState();
    _loadApplicants();
  }

  Future<void> _loadApplicants() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await JobApplicationService.instance.fetchBookingApplicants(widget.bookingId);
      setState(() {
        _applicants = res['applicants'] as List<dynamic>? ?? [];
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _handleAccept(String appId) async {
    setState(() {
      _acceptingAppId = appId;
    });
    try {
      await JobApplicationService.instance.acceptApplicant(widget.bookingId, appId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Worker accepted successfully! Booking is now assigned.'),
          backgroundColor: AppColors.success,
        ),
      );
      widget.onAccepted();
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to accept worker: $e'),
          backgroundColor: AppColors.errorDark,
        ),
      );
      setState(() {
        _acceptingAppId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.only(top: 10, bottom: 6),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.slate300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Job Applicants',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.slate800),
                ),
                IconButton(
                  icon: Icon(LucideIcons.x, color: AppColors.slate400),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Divider(height: 1),
          Expanded(
            child: _loading
                ? const AppLoader()
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            _error!,
                            style: TextStyle(color: AppColors.error),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : _applicants.isEmpty
                        ? Center(
                            child: Text(
                              'No applicants yet.',
                              style: TextStyle(color: AppColors.slate400),
                            ),
                          )
                        : ListView.separated(
                            padding: EdgeInsets.all(16),
                            itemCount: _applicants.length,
                            separatorBuilder: (_, __) => SizedBox(height: 12),
                            itemBuilder: (ctx, index) {
                              final app = _applicants[index] as Map<String, dynamic>;
                              final appId = app['application_id'] as String;
                              final workerName = app['worker_name'] as String? ?? 'Worker';
                              final skills = (app['worker_skills'] as List<dynamic>?)?.cast<String>() ?? [];
                              final status = app['application_status'] as String? ?? 'pending';
                              final isPending = status.toLowerCase() == 'pending';
                              final isAccepted = status.toLowerCase() == 'accepted';
                              final isProcessing = _acceptingAppId == appId;

                              return Container(
                                padding: EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: isAccepted ? AppColors.emerald50 : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isAccepted ? AppColors.emerald200 : AppColors.slate200,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          backgroundColor: AppColors.primary,
                                          child: Text(
                                            workerName.isNotEmpty ? workerName[0].toUpperCase() : 'W',
                                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                workerName,
                                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.slate800),
                                              ),
                                              if (skills.isNotEmpty) ...[
                                                SizedBox(height: 2),
                                                Text(
                                                  'Skills: ${skills.join(', ')}',
                                                  style: TextStyle(fontSize: 12, color: AppColors.slate500),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: isAccepted
                                                ? AppColors.successSurface
                                                : isPending
                                                    ? AppColors.primarySurface
                                                    : AppColors.slate100,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            status.humanized,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: isAccepted
                                                  ? AppColors.emerald700
                                                  : isPending
                                                      ? AppColors.primaryDark
                                                      : AppColors.slate500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (app['cover_letter'] != null && (app['cover_letter'] as String).isNotEmpty) ...[
                                      SizedBox(height: 8),
                                      Text(
                                        'Note: ${app['cover_letter']}',
                                        style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.slate600),
                                      ),
                                    ],
                                    if (isPending) ...[
                                      SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: _acceptingAppId != null ? null : () => _handleAccept(appId),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.success,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            padding: EdgeInsets.symmetric(vertical: 10),
                                          ),
                                          child: isProcessing
                                              ? SizedBox(
                                                  height: 16,
                                                  width: 16,
                                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                                )
                                              : Text(
                                                  'Accept Worker',
                                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                                ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
