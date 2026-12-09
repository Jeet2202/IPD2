// File: lib/customer/inspection_booking/inspection_summary/inspection_summary_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../models/address_model.dart';
import '../../../models/booking_model.dart';
import '../../../services/api_service.dart';
import '../../../services/booking_service.dart';
import '../../../services/razorpay_service.dart';
import '../../../l10n/app_translations.dart';

class InspectionSummaryScreen extends StatefulWidget {
  const InspectionSummaryScreen({super.key});

  @override
  State<InspectionSummaryScreen> createState() => _InspectionSummaryScreenState();
}

class _InspectionSummaryScreenState extends State<InspectionSummaryScreen> {
  final BookingService _bookingService = BookingService.instance;
  final RazorpayService _razorpayService = RazorpayService();

  AddressModel? _address;
  String _categorySlug = 'electrical';
  String _typeOfWork = 'General Diagnostic Check';
  String _problemDescription = '';
  List<String> _problemPhotos = [];
  String? _scheduledDate;
  String? _scheduledTime;
  String? _customerNotes;
  double _inspectionCharge = 99.0;

  bool _isSubmitting = false;
  String? _pendingBookingId;   // Set before opening Razorpay; used by _submitBookingPayload

  @override
  void initState() {
    super.initState();
    _razorpayService.init(
      onSuccess: () {
        // Razorpay confirmed + backend verified → submit booking
        _submitBookingPayload();
      },
      onFailure: (String message) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: AppColors.errorDark),
        );
        setState(() => _isSubmitting = false);
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _extractArgs();
    });
  }

  @override
  void dispose() {
    _razorpayService.dispose();
    super.dispose();
  }

  void _extractArgs() {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      setState(() {
        _address = args['address'] as AddressModel?;
        _categorySlug = args['category_slug'] as String? ?? 'electrical';
        _typeOfWork = args['type_of_work'] as String? ?? 'General Diagnostic Check';
        _problemDescription = args['problem_description'] as String? ?? '';
        _problemPhotos = (args['problem_photos'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];
        _scheduledDate = args['scheduled_date'] as String?;
        _scheduledTime = args['scheduled_time'] as String?;
        _customerNotes = args['customer_notes'] as String?;
        _inspectionCharge = (args['inspection_charge'] as num?)?.toDouble() ?? 99.0;
      });
    }
  }

  Future<void> _handlePaymentAndBooking() async {
    if (_address == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('missing_address_please_go_back'.tr(context))),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    String bookingId;
    if (_pendingBookingId != null && _pendingBookingId!.isNotEmpty) {
      bookingId = _pendingBookingId!;
    } else {
      try {
        final payload = CreateBookingPayload(
          addressId: _address!.id,
          bookingType: 'inspection_request',
          categorySlug: _categorySlug,
          problemDescription: '[$_typeOfWork] $_problemDescription',
          problemPhotos: _problemPhotos,
          scheduledDate: _scheduledDate,
          scheduledTime: _scheduledTime,
          customerNotes: _customerNotes,
        );
        final result = await _bookingService.createBooking(payload);
        bookingId = result.id;
        _pendingBookingId = bookingId;
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.errorDark),
        );
        return;
      } catch (_) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not create booking. Please try again.'),
            backgroundColor: AppColors.errorDark,
          ),
        );
        return;
      }
    }

    setState(() => _isSubmitting = false);

    // Open Razorpay payment sheet
    // Success callback (_razorpayService.init onSuccess) calls _submitBookingPayload
    _pendingBookingId = bookingId;
    await _razorpayService.openInspectionPayment(
      bookingId: bookingId,
      amountRupees: _inspectionCharge,
      customerName: (_address?.fullName.isNotEmpty == true) ? _address!.fullName : 'Customer',
      customerPhone: _address?.phone ?? '',
      customerEmail: '',
    );
  }

  Future<void> _submitBookingPayload() async {
    // Booking was already created in _handlePaymentAndBooking before opening Razorpay.
    // Payment has been verified by backend. Simply navigate to the success screen.
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.bookingSuccess,
      (route) => route.isFirst || route.settings.name == AppRoutes.customerHome,
      arguments: {'booking_id': _pendingBookingId},
    );
  }

  @override
  Widget build(BuildContext context) {
    final catTitle = _categorySlug
        .replaceAll('-', ' ')
        .replaceAll('_', ' ')
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('inspection_summary'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20, 16, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Title (no banner — hierarchy comes from type, not colour) ──
                Text(
                  '$catTitle inspection',
                  style: const TextStyle(
                    fontSize: 22,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _typeOfWork,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),

                SizedBox(height: 24),

                // ── Schedule & Address Details Card ─────────────────────
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(LucideIcons.calendar, size: 18, color: AppColors.textPrimary),
                          SizedBox(width: 10),
                          Text('schedule'.tr(context), style: TextStyle(fontSize: 13, color: AppColors.slate500)),
                          Spacer(),
                          Text(
                            '${_scheduledDate ?? "ASAP"} • ${_scheduledTime ?? "Flexible"}',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.slate900),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      Divider(color: AppColors.slate100, height: 1),
                      SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(LucideIcons.mapPin, size: 18, color: AppColors.textPrimary),
                          SizedBox(width: 10),
                          Text('location'.tr(context), style: TextStyle(fontSize: 13, color: AppColors.slate500)),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _address != null ? '${_address!.label}: ${_address!.shortAddress}' : 'No address selected',
                              textAlign: TextAlign.right,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.slate900),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24),

                // ── Diagnosis Fee Breakdown Card ──────────────────────
                Text('fee_breakdown'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                SizedBox(height: 10),

                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('diagnostic_visit_charge'.tr(context), style: TextStyle(fontSize: 13, color: AppColors.slate500)),
                          Text('₹${_inspectionCharge.toStringAsFixed(2)}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('taxes_gst_18'.tr(context), style: TextStyle(fontSize: 13, color: AppColors.slate500)),
                          Text('included'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.green600)),
                        ],
                      ),
                      SizedBox(height: 12),
                      Divider(color: AppColors.slate100, height: 1),
                      SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('total_payable_now'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                          Text('₹${_inspectionCharge.toStringAsFixed(2)}', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // ── Fee Waiver Highlight ──────────────────────────────
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primaryBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(LucideIcons.award, color: AppColors.textPrimary, size: 24),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text('100_of_this_99_fee'.tr(context),
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom Pay & Book Button ────────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.divider)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handlePaymentAndBooking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('pay_99_book_inspection'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            SizedBox(width: 8),
                            Icon(LucideIcons.arrowRight, size: 20),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
