import 'package:oops/widgets/lucide_3d.dart';
// File: lib/worker/work/worker_booking_detail_screen.dart

import '../../utils/extensions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/theme/app_colors.dart';
import '../../models/booking_model.dart';
import '../../models/review_model.dart';
import '../../services/booking_service.dart';
import '../../services/review_service.dart';
import '../../widgets/booking_timeline_widget.dart';
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../../widgets/review_display_card.dart';
import '../../widgets/booking_communication_section.dart';
import '../../widgets/worker_voice_summary_button.dart';
import '../../services/socket_service.dart';
import '../../services/worker_tracking_service.dart';
import '../quotations/quotation_form_screen.dart';
import 'worker_complete_job_dialog.dart';
import '../../l10n/app_translations.dart';
import '../../widgets/language_selector_widget.dart';
import '../../widgets/network_image_x.dart';
import '../../shared/utils/category_helper.dart';

class WorkerBookingDetailScreen extends StatefulWidget {
  final BookingModel booking;

  const WorkerBookingDetailScreen({super.key, required this.booking});

  @override
  State<WorkerBookingDetailScreen> createState() =>
      _WorkerBookingDetailScreenState();
}

class _WorkerBookingDetailScreenState
    extends State<WorkerBookingDetailScreen> {
  late BookingModel _booking;
  ReviewModel? _customerReview;
  bool _isActionLoading = false;
  final SocketService _socketService = SocketService();

  StreamSubscription<Position>? _positionStream;
  bool _isLocationSharing = false;
  double? _distanceMeters;
  int? _etaMinutes;
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
    _setupTracking();
    _fetchReviewIfCompleted();
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _refreshBookingData();
    });
  }

  void _setupTracking() {
    _socketService.joinBookingTracking(_booking.id);
    _socketService.onBookingStatusUpdated(_onBookingStatusUpdated);
    _checkLocationSharing();
  }

  void _checkLocationSharing() {
    final shouldShare = _booking.isWorkerEnRoute || _booking.isArrived || _booking.isInProgress;
    if (shouldShare && !_isLocationSharing) {
      _startLocationSharing();
    } else if (!shouldShare && _isLocationSharing) {
      _stopLocationSharing();
    }
  }

  Future<void> _startLocationSharing() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    setState(() => _isLocationSharing = true);
    
    try {
      await WorkerTrackingService.instance.startTracking(_booking.id);
    } catch (e) {
      debugPrint("Background tracking start failed: $e");
    }

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((Position position) {
      if (!mounted || _booking.addressSnapshot.latitude == null || _booking.addressSnapshot.longitude == null) return;

      final customerLat = _booking.addressSnapshot.latitude!;
      final customerLng = _booking.addressSnapshot.longitude!;
      
      final distance = Geolocator.distanceBetween(
        position.latitude, position.longitude, customerLat, customerLng
      );
      
      // Assume 30 km/h average speed (8.33 m/s)
      final eta = (distance / 8.33 / 60).round();

      setState(() {
        _distanceMeters = distance;
        _etaMinutes = eta;
      });

      _socketService.emitWorkerLocation(
        _booking.id,
        position.latitude,
        position.longitude,
        distance,
        eta,
      );
    });
  }

  void _stopLocationSharing() {
    _positionStream?.cancel();
    _positionStream = null;
    WorkerTrackingService.instance.stopTracking();
    if (mounted) setState(() => _isLocationSharing = false);
  }

  void _onBookingStatusUpdated(dynamic data) async {
    if (data is Map && data['booking_id'] == _booking.id) {
      // Re-fetch to get latest status (e.g., customer confirmation)
      try {
        final updated = await BookingService.instance.getWorkerBooking(_booking.id);
        if (mounted) {
          setState(() {
            _booking = updated;
          });
          _checkLocationSharing();
          _fetchReviewIfCompleted();
        }
      } catch (e) {
        // Handle error silently or log
      }
    }
  }

  Future<void> _refreshBookingData() async {
    try {
      final updated = await BookingService.instance.getWorkerBooking(_booking.id);
      if (mounted) {
        setState(() {
          _booking = updated;
        });
        _checkLocationSharing();
        _fetchReviewIfCompleted();
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    _stopLocationSharing();
    _socketService.leaveBookingTracking(_booking.id);
    _socketService.offBookingStatusUpdated(_onBookingStatusUpdated);
    super.dispose();
  }

  Future<void> _fetchReviewIfCompleted() async {
    if (_booking.isCustomerConfirmed || _booking.status == 'completed') {
      final rev = await ReviewService().getReviewByBooking(_booking.id);
      if (mounted && rev != null) {
        setState(() => _customerReview = rev);
      }
    }
  }

  Future<void> _performAction(Future<BookingModel> Function() action) async {
    setState(() => _isActionLoading = true);
    try {
      final updated = await action();
      if (!mounted) return;
      setState(() {
        _booking = updated;
        _isActionLoading = false;
      });
      _checkLocationSharing();
      _fetchReviewIfCompleted();
      _socketService.emitBookingStatusUpdate(updated.id, updated.status);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated to ${updated.status.humanized}'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isActionLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_friendlyError(e.toString())),
          backgroundColor: AppColors.errorDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  String _friendlyError(String raw) {
    if (raw.contains('INVALID_STATUS_TRANSITION')) return 'Invalid status transition.';
    if (raw.contains('BOOKING_TERMINATED')) return 'This booking is already closed.';
    if (raw.contains('BOOKING_ACCESS_DENIED')) return 'You are not the assigned worker.';
    if (raw.contains('BOOKING_NOT_FOUND')) return 'Booking not found.';
    return raw.length > 120 ? '${raw.substring(0, 120)}...' : raw;
  }

  void _handleStartTravel() async {
    await _performAction(() => BookingService.instance.startTravel(_booking.id));
    if (_booking.isWorkerEnRoute) {
      try {
        await WorkerTrackingService.instance.startTracking(_booking.id);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Tracking issue: $e')),
          );
        }
      }
      final addr = _booking.addressSnapshot;
      if (addr != null) {
        await _openMapsForAddress(addr);
      }
    }
  }

  void _handleArrived() async {
    await WorkerTrackingService.instance.stopTracking();
    await _performAction(() => BookingService.instance.markArrived(_booking.id));
  }

  void _handleStartWork() {
    _performAction(() => BookingService.instance.startWork(_booking.id));
  }

  void _handleCompleteWork() async {
    await WorkerCompleteJobDialog.show(
      context,
      onConfirm: (notes, summary) async {
        await _performAction(
          () => BookingService.instance.completeWork(
            _booking.id,
            notes: notes,
            summary: summary,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasAction = _booking.isAssigned ||
        _booking.isWorkerEnRoute ||
        _booking.isArrived ||
        _booking.isInProgress;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(true);
      },
      child: Scaffold(        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(LucideIcons.arrowLeft),
            onPressed: () => Navigator.of(context).pop(true),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _booking.bookingNumber,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate900,
                ),
              ),
              Text(
                AppTranslations.getLocalizedName(context, _booking.serviceSnapshot.name),
                style: const TextStyle(fontSize: 11, color: AppColors.slate500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          actions: [
            WorkerVoiceSummaryButton(
              screenName: 'booking_detail',
              getScreenData: () => {
                'booking_number': _booking.bookingNumber,
                'service': _booking.serviceSnapshot.name,
                'status': _booking.status,
                'customer_city': _booking.addressSnapshot.city,
                'scheduled_date': _booking.scheduledDate?.toString() ?? 'ASAP',
                'scheduled_time': _booking.scheduledTime ?? 'Flexible',
                'estimated_price': _booking.estimatedPrice ?? 0,
                'is_inspection': _booking.isInspectionRequest,
                if (_distanceMeters != null)
                  'distance_km': (_distanceMeters! / 1000).toStringAsFixed(1),
                if (_etaMinutes != null) 'eta_minutes': _etaMinutes,
              },
            ),
            IconButton(
              icon: const Icon(LucideIcons.globe, color: AppColors.primary),
              tooltip: 'Select Language',
              onPressed: () => LanguageSelectorWidget.show(context),
            ),
            IconButton(
              icon: const Icon(LucideIcons.refreshCw, color: AppColors.slate500),
              onPressed: _fetchReviewIfCompleted,
            ),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, hasAction ? 100 : 24),
          children: [
            // ── Job hero: photo, name, status, progress, price ────
            _buildHero(),
            const SizedBox(height: 16),

            // ── Customer Rating & Review (if available) ───────────
            if (_customerReview != null) ...[
              ReviewDisplayCard(
                review: _customerReview!,
                titleText: 'Customer Rating & Review',
              ),
              const SizedBox(height: 16),
            ],

            // ── Customer & Address Card ────────────────────────────
            _buildCustomerAddressCard(),
            const SizedBox(height: 16),

            // ── Location Sharing Status ────────────────────────────
            if (_booking.isWorkerEnRoute || _booking.isArrived || _booking.isInProgress) ...[
              _buildLocationSharingCard(),
              const SizedBox(height: 16),
            ],

            // ── Communication Section ────────────────────────────
            BookingCommunicationSection(
              booking: _booking,
              currentUserId: _booking.workerId ?? '',
              isWorker: true,
            ),
            const SizedBox(height: 16),

            // ── Service & Price Card ──────────────────────────────
            _buildServiceCard(),
            const SizedBox(height: 16),

            // ── Completion Summary & Photos ───────────────────────
            if (_booking.isWorkCompleted ||
                _booking.isCustomerConfirmed) ...[
              _buildCompletionCard(),
              const SizedBox(height: 16),
            ],

            // ── Timeline Audit Log ─────────────────────────────────
            if (_booking.timeline.isNotEmpty) ...[
              BookingTimelineWidget(events: _booking.timeline),
              const SizedBox(height: 16),
            ],
          ],
        ),

        // ── Sticky Lifecycle Action Footer ────────────────────────
        bottomNavigationBar: hasAction
            ? _buildActionFooter()
            : _booking.isWorkCompleted
                ? _buildWaitingFooter()
                : _booking.isCustomerConfirmed
                    ? _buildCompletedFooter()
                    : null,
      ),
    );
  }

  void _showSnackBar(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _openMapsForAddress(AddressSnapshotModel addr) async {
    final fullAddrStr = addr.shortAddress.isNotEmpty ? addr.shortAddress : 'Customer Location';

    await Clipboard.setData(ClipboardData(text: fullAddrStr));

    // Prefer exact lat/lng query if coordinates exist
    final String googleMapsUrl;
    if (addr.latitude != null && addr.longitude != null && addr.latitude != 0 && addr.longitude != 0) {
      googleMapsUrl = 'https://www.google.com/maps/search/?api=1&query=${addr.latitude},${addr.longitude}';
    } else {
      final encodedQuery = Uri.encodeComponent(fullAddrStr);
      googleMapsUrl = 'https://www.google.com/maps/search/?api=1&query=$encodedQuery';
    }

    final primaryUri = Uri.parse(googleMapsUrl);

    try {
      // 1. Direct external application launch (opens Google Maps App or Default Web Browser)
      bool launched = await launchUrl(
        primaryUri,
        mode: LaunchMode.externalApplication,
      );

      // 2. Fallback to platform default mode if external app mode failed
      if (!launched) {
        launched = await launchUrl(
          primaryUri,
          mode: LaunchMode.platformDefault,
        );
      }

      // 3. Fallback to direct maps.google.com link
      if (!launched) {
        final altUri = Uri.parse('https://maps.google.com/?q=${Uri.encodeComponent(fullAddrStr)}');
        await launchUrl(altUri, mode: LaunchMode.externalApplication);
      }

      _showSnackBar('Address copied & opening Google Maps...');
    } catch (_) {
      try {
        final geoUri = Uri.parse('geo:0,0?q=${Uri.encodeComponent(fullAddrStr)}');
        await launchUrl(geoUri, mode: LaunchMode.externalApplication);
      } catch (_) {
        _showSnackBar('Address copied to clipboard.');
      }
    }
  }

  Color get _heroColor {
    if (_booking.isCancelled) return AppColors.error;
    if (_booking.isCustomerConfirmed) return AppColors.successDark;
    if (_booking.isWorkCompleted) return AppColors.teal600;
    if (_booking.isInProgress) return AppColors.amber800;
    if (_booking.isArrived) return AppColors.violet600;
    if (_booking.isWorkerEnRoute) return AppColors.teal600;
    if (_booking.isAssigned) return AppColors.primary;
    return AppColors.slate400;
  }

  String _heroStatus(BuildContext c) {
    if (_booking.isCancelled) return 'st_cancelled'.tr(c);
    if (_booking.isCustomerConfirmed) return 'st_done'.tr(c);
    if (_booking.isWorkCompleted) return 'st_waiting'.tr(c);
    if (_booking.isInProgress) return 'st_working'.tr(c);
    if (_booking.isArrived) return 'st_arrived'.tr(c);
    if (_booking.isWorkerEnRoute) return 'st_en_route'.tr(c);
    if (_booking.isAssigned) return 'st_assigned'.tr(c);
    return _booking.status.humanized;
  }

  int get _heroStep {
    if (_booking.isCustomerConfirmed) return 5;
    if (_booking.isWorkCompleted) return 4;
    if (_booking.isInProgress) return 3;
    if (_booking.isArrived) return 2;
    if (_booking.isWorkerEnRoute) return 1;
    return 0;
  }

  Widget _buildHero() {
    final color = _heroColor;
    final snap = _booking.serviceSnapshot;
    final price = _booking.finalPrice ?? _booking.estimatedPrice ?? snap.baseMarketPrice;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 130,
            width: double.infinity,
            child: NetworkImageX(
              CategoryHelper.getVariedServiceImageUrl('', snap.categorySlug, snap.name),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: AppColors.slate100,
                padding: const EdgeInsets.all(36),
                child: Lucide3D.asset(
                  CategoryHelper.getCategory3dAsset(
                        snap.categorySlug.isNotEmpty ? snap.categorySlug : snap.name,
                      ) ??
                      'assets/icons/doodle/toolbox.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppTranslations.getLocalizedName(context, snap.name),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18, height: 1.2, fontWeight: FontWeight.w700, color: AppColors.slate900),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(width: 14, height: 14, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text(_heroStatus(context),
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
                  ],
                ),
                if (!_booking.isCancelled) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (var i = 0; i < 5; i++) ...[
                        Expanded(
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: i < _heroStep ? color : AppColors.slate200,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                        if (i < 4) const SizedBox(width: 4),
                      ],
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.successDark.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(LucideIcons.indianRupee, size: 16, color: AppColors.successDark),
                          const SizedBox(width: 2),
                          Text(price.toStringAsFixed(0),
                              style: const TextStyle(fontSize: 20, height: 1.0, fontWeight: FontWeight.w700, color: AppColors.successDark)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    if (_booking.scheduledDate != null)
                      Expanded(
                        child: Row(
                          children: [
                            Lucide3D.asset('assets/icons/doodle/spiral_calendar.png', width: 28, height: 28),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${_booking.scheduledDate!.prettyDate}${_booking.scheduledTime != null ? '\n${_booking.scheduledTime}' : ''}',
                                style: const TextStyle(fontSize: 14, height: 1.3, fontWeight: FontWeight.w700, color: AppColors.slate700),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _callCustomer(String phone) async {
    final number = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (number.isEmpty) return;
    final uri = Uri.parse('tel:$number');
    if (!await launchUrl(uri)) {
      _showSnackBar(phone);
    }
  }

  Widget _bigAction({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 42,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 17),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, maxLines: 1, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerAddressCard() {
    final addr = _booking.addressSnapshot;
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.user, color: AppColors.slate900, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    addr.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.slate900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _bigAction(
                  icon: LucideIcons.phone,
                  label: addr.phone.isEmpty ? '—' : 'Call',
                  color: AppColors.primary,
                  onTap: () => _callCustomer(addr.phone),
                ),
                const SizedBox(width: 10),
                _bigAction(
                  icon: LucideIcons.navigation,
                  label: 'Maps',
                  color: AppColors.primary,
                  onTap: () => _openMapsForAddress(addr),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () => _openMapsForAddress(addr),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.slate50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.mapPin, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        addr.shortAddress.isNotEmpty ? addr.shortAddress : 'Customer Location',
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(LucideIcons.externalLink, size: 16, color: AppColors.primary),
                  ],
                ),
              ),
            ),
            if (addr.landmark != null && addr.landmark!.isNotEmpty) ...[
              const SizedBox(height: 6),
              _infoRow(LucideIcons.flag, 'Landmark: ${addr.landmark}'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLocationSharingCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.slate200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _isLocationSharing ? LucideIcons.locateFixed : Icons.gps_off_rounded,
                  color: _isLocationSharing ? AppColors.success : AppColors.slate400,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'Location Sharing',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.slate900),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _isLocationSharing ? AppColors.green50 : AppColors.slate100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _isLocationSharing ? 'Enabled' : 'Disabled',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _isLocationSharing ? AppColors.green700 : AppColors.slate500,
                    ),
                  ),
                ),
              ],
            ),
            if (_isLocationSharing) ...[
              const Divider(height: 24),
              if (_distanceMeters != null)
                _infoRow(LucideIcons.route, 'Distance to Customer: ${(_distanceMeters! / 1000).toStringAsFixed(1)} km'),
              const SizedBox(height: 8),
              if (_etaMinutes != null)
                _infoRow(LucideIcons.timer, 'Estimated Time of Arrival: $_etaMinutes min'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCard() {
    final isCustom = _booking.isCustomService;
    final isInspection = _booking.isInspectionRequest;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isInspection
                      ? LucideIcons.search
                      : isCustom
                          ? LucideIcons.squarePen
                          : LucideIcons.wrench,
                  color: isInspection
                      ? AppColors.violet600
                      : isCustom
                          ? AppColors.orange600
                          : AppColors.primary,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  isInspection
                      ? 'Inspection Request Details'
                      : isCustom
                          ? 'Custom Service Scope'
                          : 'Service Details',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.slate900),
                ),
              ],
            ),
            const Divider(height: 16),
            if (isCustom) ...[
              _infoRow(Icons.title_rounded, 'Title: ${_booking.customTitle ?? _booking.serviceSnapshot.name}'),
              const SizedBox(height: 6),
              if (_booking.customDescription != null && _booking.customDescription!.isNotEmpty) ...[
                _infoRow(LucideIcons.fileText, 'Requirements: ${_booking.customDescription}'),
                const SizedBox(height: 6),
              ],
              _infoRow(
                LucideIcons.banknote,
                'Estimated Budget: ${_booking.customBudget != null ? "₹${_booking.customBudget!.toStringAsFixed(0)}" : "Flexible"}',
              ),
              const SizedBox(height: 6),
              _infoRow(LucideIcons.layoutGrid, 'Category: ${(_booking.categorySlug ?? "general").humanized}'),
            ] else if (isInspection) ...[
              _infoRow(Icons.category_outlined, 'Category: ${(_booking.categorySlug ?? _booking.serviceSnapshot.categorySlug).toUpperCase()}'),
              const SizedBox(height: 6),
              _infoRow(
                LucideIcons.clipboardX,
                'Problem Description: ${_booking.problemDescription ?? "Site diagnostic requested"}',
              ),
              if (_booking.inspectionStatus != null) ...[
                const SizedBox(height: 6),
                _infoRow(
                  LucideIcons.chartLine,
                  'Inspection Status: ${_booking.inspectionStatus!.humanized}',
                ),
              ],
            ] else ...[
              _infoRow(LucideIcons.wrench, _booking.serviceSnapshot.name),
              const SizedBox(height: 6),
              _infoRow(
                Icons.attach_money_rounded,
                'Est. Price: ₹${(_booking.estimatedPrice ?? _booking.serviceSnapshot.baseMarketPrice).toStringAsFixed(0)}',
              ),
              const SizedBox(height: 6),
              _infoRow(
                LucideIcons.timer,
                'Est. Duration: ${_booking.serviceSnapshot.estimatedDurationMinutes} min',
              ),
            ],
            if (_booking.customerNotes != null && _booking.customerNotes!.isNotEmpty) ...[
              const SizedBox(height: 6),
              _infoRow(LucideIcons.stickyNote, 'Customer Note: ${_booking.customerNotes}'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.slate500),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 15, height: 1.3, color: AppColors.slate700),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletionCard() {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.circleCheck, color: AppColors.success, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'Completion Summary',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.slate900),
                ),
              ],
            ),
            const Divider(height: 16),
            if (_booking.completionNotes != null) ...[
              _infoRow(LucideIcons.stickyNote, 'Notes: ${_booking.completionNotes}'),
              const SizedBox(height: 6),
            ],
            if (_booking.workSummary != null) ...[
              _infoRow(Icons.summarize_outlined, 'Summary: ${_booking.workSummary}'),
              const SizedBox(height: 8),
            ],
            if (_booking.afterPhotos.isNotEmpty) ...[
              const Text(
                'After Photos',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.slate500),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _booking.afterPhotos.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: NetworkImageX(
                      _booking.afterPhotos[i],
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 80,
                        height: 80,
                        color: AppColors.slate200,
                        child: const Icon(LucideIcons.imageOff),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _handleAcceptInspection() async {
    setState(() => _isActionLoading = true);
    try {
      final updated = await BookingService.instance.acceptInspection(_booking.id);
      if (mounted) setState(() => _booking = updated);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to accept inspection: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  Future<void> _handleScheduleInspection() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (picked == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null || !mounted) return;

    final scheduledAt = DateTime(picked.year, picked.month, picked.day, time.hour, time.minute);

    setState(() => _isActionLoading = true);
    try {
      final updated = await BookingService.instance.scheduleInspection(_booking.id, scheduledAt);
      if (mounted) setState(() => _booking = updated);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to schedule inspection: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  Future<void> _handleCompleteInspection() async {
    setState(() => _isActionLoading = true);
    try {
      final updated = await BookingService.instance.completeInspection(_booking.id);
      if (mounted) setState(() => _booking = updated);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to complete inspection: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isActionLoading = false);
    }
  }

  Widget _buildActionFooter() {
    if (_booking.isInspectionRequest) {
      String label;
      IconData icon;
      Color color;
      VoidCallback action;

      if (_booking.inspectionStatus == null || _booking.inspectionStatus == 'pending') {
        label = 'Accept Inspection Visit';
        icon = LucideIcons.circleCheck;
        color = AppColors.primary;
        action = _handleAcceptInspection;
      } else if (_booking.inspectionStatus == 'accepted') {
        label = 'Schedule Visit Date/Time';
        icon = LucideIcons.calendarDays;
        color = AppColors.primary;
        action = _handleScheduleInspection;
      } else if (_booking.inspectionStatus == 'scheduled') {
        label = 'Mark Inspection Completed';
        icon = LucideIcons.circleCheck;
        color = AppColors.violet600;
        action = _handleCompleteInspection;
      } else {
        label = 'Convert to Service Quotation';
        icon = LucideIcons.fileText;
        color = AppColors.slate900;
        action = () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => QuotationFormScreen(
                bookingId: _booking.id,
                applicationId: _booking.id,
                bookingNumber: _booking.bookingNumber,
                serviceName: _booking.serviceSnapshot.name,
              ),
            ),
          );
        };
      }

      return Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, -4))],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton.icon(
            onPressed: _isActionLoading ? null : action,
            icon: _isActionLoading
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Icon(icon, size: 20),
            label: Text(
              _isActionLoading ? 'Updating...' : label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
          ),
        ),
      );
    }

    String label;
    IconData icon;
    Color color;
    VoidCallback action;

    if (_booking.isAssigned) {
      label = 'act_start_travel'.tr(context);
      icon = LucideIcons.navigation;
      color = AppColors.successDark;
      action = _handleStartTravel;
    } else if (_booking.isWorkerEnRoute) {
      label = 'act_arrived'.tr(context);
      icon = LucideIcons.mapPinCheck;
      color = AppColors.successDark;
      action = _handleArrived;
    } else if (_booking.isArrived) {
      label = 'act_start_work'.tr(context);
      icon = LucideIcons.play;
      color = AppColors.successDark;
      action = _handleStartWork;
    } else {
      label = 'act_finish_work'.tr(context);
      icon = LucideIcons.circleCheck;
      color = AppColors.successDark;
      action = _handleCompleteWork;
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, -4))],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 44,
        child: ElevatedButton.icon(
          onPressed: _isActionLoading ? null : action,
          icon: _isActionLoading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Icon(icon, size: 20),
          label: Text(
            _isActionLoading ? '...' : label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
        ),
      ),
    );
  }

  Widget _buildWaitingFooter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, -4))],
      ),
      child: Container(
        width: double.infinity,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.teal50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.teal200),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.hourglass, color: AppColors.teal700, size: 18),
            const SizedBox(width: 8),
            Text(
              'Waiting for Customer Confirmation',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.teal700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedFooter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, -4))],
      ),
      child: Container(
        width: double.infinity,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.green50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.green200),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.badgeCheck, color: AppColors.green700, size: 18),
            const SizedBox(width: 8),
            Text(
              _booking.isCancelled ? 'Booking Cancelled' : 'Booking Completed',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: _booking.isCancelled ? AppColors.red700 : AppColors.green700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
