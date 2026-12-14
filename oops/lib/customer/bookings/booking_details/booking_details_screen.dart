import '../../../utils/extensions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../models/booking_model.dart';
import '../../../models/review_model.dart';
import '../../../services/api_service.dart';
import '../../../services/booking_service.dart';
import '../../../services/review_service.dart';
import '../../../services/razorpay_service.dart';
import '../../../widgets/booking_lifecycle_stepper.dart';
import '../../../widgets/booking_timeline_widget.dart';
import '../../../widgets/review_dialog.dart';
import '../../../widgets/review_display_card.dart';
import '../../../widgets/booking_communication_section.dart';
import '../../../widgets/live_tracking_map_widget.dart';
import '../../../services/socket_service.dart';
import '../../../l10n/app_translations.dart';
import '../../../widgets/language_selector_widget.dart';
import '../../quotations/customer_quotations_screen.dart';
import '../../../widgets/network_image_x.dart';
import '../../../widgets/app_loader.dart';

class BookingDetailsScreen extends StatefulWidget {
  final BookingModel? booking;
  final String? bookingId;

  const BookingDetailsScreen({
    super.key,
    this.booking,
    this.bookingId,
  });

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  final BookingService _bookingService = BookingService.instance;
  final RazorpayService _razorpayService = RazorpayService();

  BookingModel? _booking;
  ReviewModel? _existingReview;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isConfirming = false;
  bool _isProcessingPayment = false;
  final SocketService _socketService = SocketService();

  // Tracking data
  double? _workerLat;
  double? _workerLng;
  int? _etaMinutes;
  double? _distanceMeters;
  String? _lastUpdated;
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;

    _razorpayService.init(
      onSuccess: _onRazorpaySuccess,
      onFailure: _onRazorpayFailure,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_booking == null) {
        _extractArgsAndFetch();
      } else {
        setState(() => _isLoading = false);
        _setupTracking();
        _fetchReviewIfCompleted(_booking!.id);
      }
    });

    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted) return;
      if (_booking != null) {
        _fetchBookingById(_booking!.id, isSilentRefresh: true);
        _fetchLiveLocation(_booking!.id);
      } else if (widget.bookingId != null) {
        _fetchBookingById(widget.bookingId!, isSilentRefresh: true);
      }
    });
  }

  Future<void> _fetchLiveLocation(String bookingId) async {
    try {
      final res = await ApiService.instance.get('/tracking/$bookingId');
      if (!mounted) return;
      if (res != null && res['worker_location'] != null) {
        setState(() {
          _workerLat = (res['worker_location']['latitude'] as num?)?.toDouble();
          _workerLng = (res['worker_location']['longitude'] as num?)?.toDouble();
          if (res['last_updated_at'] != null) {
            final dt = DateTime.tryParse(res['last_updated_at']);
            if (dt != null) {
              _lastUpdated = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
            }
          }
        });
      }
    } catch (e) {
      debugPrint("Polling live location failed: $e");
    }
  }

  Future<void> _onRazorpaySuccess() async {
    if (!mounted || _booking == null) return;
    setState(() {
      _isProcessingPayment = false;
    });

    // Refresh booking details to get payment_status: PAID
    await _fetchBookingById(_booking!.id, isSilentRefresh: true);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('payment_successful_proceeding_to_service'.tr(context)),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    _handleConfirmCompletion();
  }

  void _onRazorpayFailure(String message) {
    if (!mounted) return;
    setState(() {
      _isProcessingPayment = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment cancelled or failed: $message'),
        backgroundColor: AppColors.errorDark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _handlePaymentAndCompletion() async {
    if (_booking == null || _isProcessingPayment || _isConfirming) return;

    final double amount = _booking!.isInspectionRequest
        ? (_booking!.inspectionCharge ?? 99.0)
        : (_booking!.finalPrice ?? _booking!.estimatedPrice ?? 0.0);

    if (amount <= 0 || _booking!.isPaid) {
      _handleConfirmCompletion();
      return;
    }

    setState(() => _isProcessingPayment = true);

    try {
      if (_booking!.isInspectionRequest) {
        await _razorpayService.openInspectionPayment(
          bookingId: _booking!.id,
          amountRupees: amount,
          customerName: _booking!.addressSnapshot.fullName,
          customerPhone: _booking!.addressSnapshot.phone,
          customerEmail: 'customer@ally.com',
        );
      } else {
        await _razorpayService.openServicePayment(
          bookingId: _booking!.id,
          amountRupees: amount,
          description: 'Payment for ${_booking!.serviceSnapshot.name} (${_booking!.bookingNumber})',
          customerName: _booking!.addressSnapshot.fullName,
          customerPhone: _booking!.addressSnapshot.phone,
          customerEmail: 'customer@ally.com',
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessingPayment = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open payment window: ${e.toString()}'),
          backgroundColor: AppColors.errorDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _setupTracking() {
    if (_booking == null) return;
    _socketService.joinBookingTracking(_booking!.id);
    _socketService.onBookingStatusUpdated(_onBookingStatusUpdated);
    _socketService.onWorkerLocationUpdated(_onWorkerLocationUpdated);
    _fetchLiveLocation(_booking!.id);
  }

  void _onWorkerLocationUpdated(dynamic data) {
    if (data is Map && data['booking_id'] == _booking?.id) {
      if (!mounted) return;
      setState(() {
        _workerLat = (data['lat'] as num?)?.toDouble();
        _workerLng = (data['lng'] as num?)?.toDouble();
        _distanceMeters = (data['distance'] as num?)?.toDouble();
        _etaMinutes = (data['eta'] as num?)?.toInt();
        
        if (data['timestamp'] != null) {
          final dt = DateTime.tryParse(data['timestamp']);
          if (dt != null) {
            _lastUpdated = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
          }
        }
      });
    }
  }

  void _onBookingStatusUpdated(dynamic data) {
    if (data is Map && data['booking_id'] == _booking?.id) {
      // Re-fetch booking from backend to get fresh timeline and status
      _fetchBookingById(_booking!.id, isSilentRefresh: true);
    }
  }

  @override
  void dispose() {
    _razorpayService.dispose();
    _autoRefreshTimer?.cancel();
    if (_booking != null) {
      _socketService.leaveBookingTracking(_booking!.id);
      _socketService.offBookingStatusUpdated(_onBookingStatusUpdated);
      _socketService.offWorkerLocationUpdated(_onWorkerLocationUpdated);
    }
    super.dispose();
  }

  void _extractArgsAndFetch() {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      if (args['booking'] is BookingModel) {
        final b = args['booking'] as BookingModel;
        setState(() {
          _booking = b;
          _isLoading = false;
        });
        _setupTracking();
        _fetchReviewIfCompleted(b.id);
        return;
      }
      final id = args['booking_id'] as String?;
      if (id != null && id.isNotEmpty) {
        _fetchBookingById(id);
        return;
      }
    } else if (args is BookingModel) {
      setState(() {
        _booking = args;
        _isLoading = false;
      });
      _setupTracking();
      _fetchReviewIfCompleted(args.id);
      return;
    } else if (widget.bookingId != null) {
      _fetchBookingById(widget.bookingId!);
      return;
    }

    setState(() {
      _isLoading = false;
      _errorMessage = 'No booking information provided.';
    });
  }

  Future<void> _fetchReviewIfCompleted(String bookingId) async {
    if (_booking == null) return;
    if (_booking!.isCustomerConfirmed || _booking!.status == 'completed') {
      final rev = await ReviewService().getReviewByBooking(bookingId);
      if (mounted && rev != null) {
        setState(() => _existingReview = rev);
      }
    }
  }

  Future<void> _fetchBookingById(String id, {bool isSilentRefresh = false}) async {
    if (!isSilentRefresh) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final b = await _bookingService.getBookingById(id);
      ReviewModel? rev;
      if (b.isCustomerConfirmed || b.status == 'completed') {
        rev = await ReviewService().getReviewByBooking(b.id);
      }
      if (!mounted) return;
      
      final bool isFirstLoad = _booking == null;
      setState(() {
        _booking = b;
        _existingReview = rev;
        _isLoading = false;
      });
      
      if (isFirstLoad) {
        _setupTracking();
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load booking details. Please try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleConfirmCompletion() async {
    if (_booking == null || _isConfirming) return;

    // Strict Payment Gate: If work is completed and unpaid, trigger payment modal first
    final double payableAmount = _booking!.finalPrice ?? _booking!.estimatedPrice ?? 0.0;
    if (_booking!.isWorkCompleted && !_booking!.isPaid && payableAmount > 0) {
      await _handlePaymentAndCompletion();
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('confirm_service_completion'.tr(context), style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text(
          _booking!.isPaid
              ? 'Payment of ₹${payableAmount.toStringAsFixed(0)} verified! Are you satisfied with the completed work? Confirming will mark the service as completed.'
              : 'Are you satisfied with the completed work? Confirming will mark the service as officially accepted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('cancel'.tr(context), style: TextStyle(color: AppColors.slate500)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.teal600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('confirm_accept'.tr(context), style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isConfirming = true);

    try {
      final updated = await _bookingService.confirmCompletion(_booking!.id);
      if (!mounted) return;

      setState(() {
        _booking = updated;
        _isConfirming = false;
      });

      _socketService.emitBookingStatusUpdate(updated.id, updated.status);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('service_completion_accepted_successfully'.tr(context)),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      _promptReviewDialog();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isConfirming = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to confirm completion: ${e.toString()}'),
          backgroundColor: AppColors.errorDark,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _promptReviewDialog() {
    if (_booking == null) return;
    ReviewDialog.show(
      context,
      bookingId: _booking!.id,
      onSubmit: (overall, punctuality, quality, professionalism, communication, title, comment, recommend) async {
        try {
          final review = await ReviewService().createReview(
            bookingId: _booking!.id,
            overallRating: overall,
            punctualityRating: punctuality,
            qualityRating: quality,
            professionalismRating: professionalism,
            communicationRating: communication,
            title: title,
            comment: comment,
            wouldRecommend: recommend,
          );
          if (!mounted) return;
          setState(() {
            _existingReview = review;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('thank_you_for_rating_your'.tr(context)),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to submit review: ${e.toString()}'),
              backgroundColor: AppColors.errorDark,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.warningDark;
      case 'assigned':
      case 'accepted':
        return AppColors.primary;
      case 'worker_en_route':
        return AppColors.aiAccent;
      case 'arrived':
        return AppColors.violet500;
      case 'in_progress':
        return AppColors.aiDark;
      case 'work_completed':
        return AppColors.teal600;
      case 'customer_confirmed':
      case 'completed':
        return AppColors.green600;
      case 'cancelled':
        return AppColors.errorDark;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('bookingdetails'.tr(context).tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(LucideIcons.globe, color: AppColors.textPrimary),
            tooltip: 'Select Language',
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
          IconButton(
            icon: Icon(LucideIcons.refreshCw, color: AppColors.slate500),
            onPressed: () {
              if (_booking != null) _fetchBookingById(_booking!.id);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const AppLoader()
            : _errorMessage != null
                ? _buildErrorView()
                : _booking == null
                    ? Center(child: Text('booking_not_found'.tr(context)))
                    : SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ── Status Banner Card ─────────────────────────
                            _buildStatusBanner(),

                            SizedBox(height: 16),

                            // ── Booking Lifecycle Stepper ───────────────────
                            BookingLifecycleStepper(booking: _booking!),

                            SizedBox(height: 20),

                            // ── Work Completion Review Card (If Work Completed) ──
                            if (_booking!.isWorkCompleted) ...[
                              _buildCompletionReviewCard(),
                              SizedBox(height: 20),
                            ],

                            // ── Submitted Review Display (If Review Exists) ────
                            if (_existingReview != null) ...[
                              ReviewDisplayCard(
                                review: _existingReview!,
                                titleText: 'Your Submitted Rating & Review',
                              ),
                              SizedBox(height: 20),
                            ] else if (_booking!.isCustomerConfirmed || _booking!.status == 'completed') ...[
                              _buildConfirmedBanner(),
                              SizedBox(height: 20),
                            ],

                            // ── Communication Section ──────────────────────────
                            BookingCommunicationSection(
                              booking: _booking!,
                              currentUserId: _booking!.customerId,
                            ),
                            SizedBox(height: 20),

                            // ── Live Worker Location ───────────────────────────
                            if (_booking!.isWorkerEnRoute || _booking!.isInProgress || _booking!.isArrived) ...[
                              LiveTrackingMapWidget(
                                customerLat: _booking!.addressSnapshot.latitude ?? 0.0,
                                customerLng: _booking!.addressSnapshot.longitude ?? 0.0,
                                workerLat: _workerLat,
                                workerLng: _workerLng,
                                distanceMeters: _distanceMeters,
                                etaMinutes: _etaMinutes,
                                lastUpdated: _lastUpdated,
                              ),
                              SizedBox(height: 20),
                            ],

                            // ── Service Details Card ───────────────────────
                            _buildServiceCard(),

                            SizedBox(height: 20),

                            // ── Address Card ──────────────────────────────
                            _buildAddressCard(),

                            SizedBox(height: 20),

                            // ── Preferred Schedule Card ───────────────────
                            _buildScheduleCard(),

                            SizedBox(height: 20),

                            // ── Inspection Problem Description (If Inspection) ──
                            if (_booking!.bookingType == 'inspection_request') ...[
                              _buildInspectionDetailsCard(),
                              SizedBox(height: 20),
                            ],

                            // ── Customer Notes Card ────────────────────────
                            if (_booking!.customerNotes != null && _booking!.customerNotes!.isNotEmpty) ...[
                              _buildNotesCard(),
                              SizedBox(height: 20),
                            ],

                            // ── Estimated Price Summary Card ───────────────
                            _buildPriceSummaryCard(),

                            SizedBox(height: 20),

                            // ── Payment Status Card ────────────────────────
                            _buildPaymentStatusCard(),

                            SizedBox(height: 20),

                            // ── Worker Quotations Button Card ───────────────
                            _buildViewQuotationsCard(),

                            SizedBox(height: 20),

                            // ── Cancel Booking Card (If Pending & Unassigned) ──
                            _buildCancelBookingCard(),

                            SizedBox(height: 20),

                            // ── Timeline Audit Log ──────────────────────────
                            if (_booking!.timeline.isNotEmpty) ...[
                              BookingTimelineWidget(events: _booking!.timeline),
                              SizedBox(height: 20),
                            ],

                            SizedBox(height: 80),
                          ],
                        ),
                      ),
      ),
      bottomNavigationBar: (_booking != null && _booking!.isWorkCompleted)
          ? Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, -4))],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: (!_booking!.isPaid && (_booking!.finalPrice ?? _booking!.estimatedPrice ?? 0.0) > 0)
                    ? ElevatedButton.icon(
                        onPressed: (_isProcessingPayment || _isConfirming) ? null : _handlePaymentAndCompletion,
                        icon: _isProcessingPayment
                            ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Icon(LucideIcons.creditCard, size: 20),
                        label: Text(
                          _isProcessingPayment
                              ? 'Opening Razorpay...'
                              : 'Pay ₹${(_booking!.finalPrice ?? _booking!.estimatedPrice ?? 0.0).toStringAsFixed(0)} & Rate Worker',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: _isConfirming ? null : _handleConfirmCompletion,
                        icon: _isConfirming
                            ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Icon(LucideIcons.badgeCheck, size: 20),
                        label: Text(
                          _isConfirming ? 'Confirming...' : 'Confirm Service Completion',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.teal600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                      ),
              ),
            )
          : (_booking != null && (_booking!.isCustomerConfirmed || _booking!.status == 'completed'))
              ? Container(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, -4))],
                  ),
                  child: _existingReview != null
                      ? Container(
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.slate100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(LucideIcons.circleCheck, color: AppColors.success, size: 20),
                              SizedBox(width: 8),
                              Text('review_submitted_thank_you'.tr(context),
                                style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.slate700, fontSize: 14),
                              ),
                            ],
                          ),
                        )
                      : SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: OutlinedButton.icon(
                            onPressed: _promptReviewDialog,
                            icon: Icon(Icons.star_rounded, size: 20, color: AppColors.warning),
                            label: Text('rate_review_worker'.tr(context),
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.slate900),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: AppColors.slate300, width: 1.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                )
              : null,
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.circleAlert, size: 56, color: AppColors.errorDark),
            SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: Text('go_back'.tr(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBanner() {
    final statusColor = _getStatusColor(_booking!.status);

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(
              _booking!.isCustomerConfirmed || _booking!.status == 'completed'
                  ? LucideIcons.circleCheck
                  : _booking!.isCancelled
                      ? LucideIcons.circleX
                      : LucideIcons.refreshCw,
              color: statusColor,
              size: 24,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _booking!.bookingNumber,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: statusColor),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _booking!.status.humanized,
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  _booking!.bookingType == 'inspection_request' ? 'Site Inspection Request' : 'Direct Service Booking',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionReviewCard() {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.green50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.green300, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.green600.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.green100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(LucideIcons.clipboardCheck, color: AppColors.green700, size: 22),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('work_marked_completed'.tr(context),
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.green800),
                    ),
                    SizedBox(height: 2),
                    Text('worker_finished_execution_please_review'.tr(context),
                      style: TextStyle(fontSize: 12, color: AppColors.green700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14),
          Divider(color: AppColors.green200, height: 1),
          SizedBox(height: 12),

          if (_booking!.completionNotes != null && _booking!.completionNotes!.isNotEmpty) ...[
            Text('worker_completion_notes'.tr(context),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.green800),
            ),
            SizedBox(height: 4),
            Text(
              _booking!.completionNotes!,
              style: TextStyle(fontSize: 13, color: AppColors.green900),
            ),
            SizedBox(height: 10),
          ],

          if (_booking!.workSummary != null && _booking!.workSummary!.isNotEmpty) ...[
            Text('work_summary'.tr(context),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.green800),
            ),
            SizedBox(height: 4),
            Text(
              _booking!.workSummary!,
              style: TextStyle(fontSize: 13, color: AppColors.green900),
            ),
            SizedBox(height: 10),
          ],

          if (_booking!.afterPhotos.isNotEmpty) ...[
            Text('completion_photos'.tr(context),
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.green800),
            ),
            SizedBox(height: 8),
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _booking!.afterPhotos.length,
                separatorBuilder: (_, __) => SizedBox(width: 8),
                itemBuilder: (_, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: NetworkImageX(
                    _booking!.afterPhotos[i],
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 80,
                      height: 80,
                      color: AppColors.slate200,
                      child: Icon(LucideIcons.imageOff),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 14),
          ],
          Text(
            _booking!.isPaid
                ? 'Tap the button below to confirm service completion and submit worker review.'
                : 'Please complete payment via Razorpay to confirm service completion and rate the worker.',
            style: TextStyle(fontSize: 12, color: AppColors.green700, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmedBanner() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.green50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.green300),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.badgeCheck, color: AppColors.green600, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('service_officially_confirmed'.tr(context),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.green800),
                ),
                SizedBox(height: 2),
                Text('you_have_verified_and_accepted'.tr(context),
                  style: TextStyle(fontSize: 12, color: AppColors.green700),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.star_rounded, color: AppColors.warning, size: 28),
            onPressed: _promptReviewDialog,
            tooltip: 'Rate & Review',
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard() {
    final svc = _booking!.serviceSnapshot;

    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('service_information'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: AppColors.primarySurface, shape: BoxShape.circle),
                child: Icon(LucideIcons.hammer, color: AppColors.textPrimary, size: 22),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(svc.name, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    SizedBox(height: 2),
                    Text('Category: ${svc.categorySlug.humanized}', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14),
          Divider(color: AppColors.slate100, height: 1),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('base_market_price'.tr(context), style: TextStyle(fontSize: 13)),
              Text('₹${svc.baseMarketPrice.toStringAsFixed(0)}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ],
          ),
          SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('estimated_duration'.tr(context), style: TextStyle(fontSize: 13)),
              Text('${svc.estimatedDurationMinutes} mins', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCancelBookingCard() {
    if (_booking == null) return const SizedBox.shrink();
    final canCancel = (_booking!.status.toLowerCase() == 'pending' || _booking!.status.toLowerCase() == 'requested') && _booking!.workerId == null;
    if (!canCancel) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.red50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.red300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Need to cancel?', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.red800)),
                SizedBox(height: 2),
                Text('You can cancel before worker assignment', style: TextStyle(fontSize: 11, color: AppColors.red700)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: () async {
              final result = await Navigator.pushNamed(
                context,
                AppRoutes.cancelBooking,
                arguments: {'booking_id': _booking!.id},
              );
              if (result == true) {
                _fetchBookingById(_booking!.id);
              }
            },
            icon: const Icon(LucideIcons.trash2, size: 16),
            label: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard() {
    final addr = _booking!.addressSnapshot;

    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('service_address'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          SizedBox(height: 12),
          Row(
            children: [
              Icon(LucideIcons.mapPin, color: AppColors.textPrimary, size: 22),
              SizedBox(width: 10),
              Text(addr.label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ],
          ),
          SizedBox(height: 8),
          Text(addr.fullName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          Text(addr.phone, style: TextStyle(fontSize: 12)),
          SizedBox(height: 6),
          Text(
            '${addr.addressLine1}${addr.addressLine2 != null ? ', ${addr.addressLine2}' : ''}\n${addr.landmark != null ? 'Landmark: ${addr.landmark}\n' : ''}${addr.city}, ${addr.state} - ${addr.postalCode}',
            style: TextStyle(fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard() {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('schedule_preferences'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          SizedBox(height: 12),
          Row(
            children: [
              Icon(LucideIcons.calendarDays, color: AppColors.textPrimary, size: 20),
              SizedBox(width: 10),
              Text(
                'Date: ${_booking!.scheduledDate?.prettyDate ?? 'ASAP / On-demand'}',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(LucideIcons.clock, color: AppColors.textPrimary, size: 20),
              SizedBox(width: 10),
              Text(
                'Time Slot: ${_booking!.scheduledTime ?? 'ASAP / Flexible'}',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInspectionDetailsCard() {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.amber50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.amber300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.clipboardX, color: AppColors.warningDark, size: 20),
              SizedBox(width: 8),
              Text('inspection_problem_description'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.amber800)),
            ],
          ),
          SizedBox(height: 10),
          Text(
            _booking!.problemDescription ?? 'No description provided.',
            style: TextStyle(fontSize: 13, color: AppColors.amber900, height: 1.4),
          ),
          if (_booking!.problemPhotos.isNotEmpty) ...[
            SizedBox(height: 14),
            Text('uploaded_photos'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.amber800)),
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _booking!.problemPhotos.map((url) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: NetworkImageX(
                    url,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 70,
                      height: 70,
                      color: AppColors.slate300,
                      child: Icon(LucideIcons.imageOff, size: 24, color: AppColors.slate400),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('customer_notes'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          SizedBox(height: 8),
          Text(
            _booking!.customerNotes!,
            style: TextStyle(fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSummaryCard() {
    final effectivePrice = _booking!.finalPrice ?? _booking!.estimatedPrice;
    final isAgreed = _booking!.finalPrice != null;

    return Container(
      padding: EdgeInsets.all(18),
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
              Text(
                isAgreed ? 'Agreed Quotation Price' : 'Estimated Price',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
              Text(
                '₹${effectivePrice?.toStringAsFixed(0) ?? '0'}',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
            ],
          ),
          if (isAgreed) ...[
            SizedBox(height: 6),
            Row(
              children: [
                Icon(LucideIcons.circleCheck, size: 14, color: AppColors.success),
                SizedBox(width: 4),
                Text('accepted_worker_quotation'.tr(context),
                  style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentStatusCard() {
    final isPaid = _booking!.isPaid;
    final effectivePrice = _booking!.finalPrice ?? _booking!.estimatedPrice ?? 0.0;
    final paymentColor = isPaid ? AppColors.green600 : AppColors.warningDark;

    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isPaid ? AppColors.green50 : AppColors.amber50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isPaid ? AppColors.green300 : AppColors.amber300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isPaid ? LucideIcons.creditCard : Icons.pending_actions_rounded,
                    color: paymentColor,
                    size: 22,
                  ),
                  SizedBox(width: 10),
                  Text('payment_status'.tr(context),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: paymentColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isPaid ? 'PAID' : 'Pending payment',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: paymentColor),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Divider(height: 1),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isPaid ? 'Amount Paid' : 'Amount Payable',
                style: TextStyle(fontSize: 13, color: AppColors.slate500),
              ),
              Text(
                '₹${effectivePrice.toStringAsFixed(0)}',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: paymentColor),
              ),
            ],
          ),
          if (isPaid && _booking!.paymentId != null && _booking!.paymentId!.isNotEmpty) ...[
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('razorpay_ref_id'.tr(context), style: TextStyle(fontSize: 12, color: AppColors.slate500)),
                Text(
                  _booking!.paymentId!,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, fontFamily: 'monospace'),
                ),
              ],
            ),
          ],
          if (!isPaid && _booking!.isWorkCompleted && effectivePrice > 0) ...[
            SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isProcessingPayment ? null : _handlePaymentAndCompletion,
                icon: _isProcessingPayment
                    ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Icon(LucideIcons.creditCard, size: 18),
                label: Text(
                  _isProcessingPayment ? 'Opening Checkout...' : 'Pay ₹${effectivePrice.toStringAsFixed(0)} via Razorpay',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildViewQuotationsCard() {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primaryBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.fileText, color: AppColors.textPrimary, size: 22),
              SizedBox(width: 10),
              Text('worker_quotations'.tr(context),
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text('review_compare_and_inspect_custom'.tr(context),
            style: TextStyle(fontSize: 12, color: AppColors.primaryLight, height: 1.3),
          ),
          SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                final accepted = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CustomerQuotationsScreen(
                      bookingId: _booking!.id,
                      bookingNumber: _booking!.bookingNumber,
                    ),
                  ),
                );
                if (accepted == true && mounted) {
                  _fetchBookingById(_booking!.id);
                }
              },
              icon: Icon(Icons.list_alt_rounded, size: 18),
              label: Text('view_received_quotations'.tr(context)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 42),
                padding: EdgeInsets.symmetric(vertical: 8),
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
