// File:
// lib/customer/bookings/cancel_booking/cancel_booking_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../services/booking_service.dart';
import '../../../l10n/app_translations.dart';

class CancelBookingScreen extends StatefulWidget {
  final String? bookingId;
  const CancelBookingScreen({super.key, this.bookingId});

  @override
  State<CancelBookingScreen> createState() => _CancelBookingScreenState();
}

class _CancelBookingScreenState extends State<CancelBookingScreen> {
  String _selectedReason = 'Booked by mistake';
  final TextEditingController _commentsController = TextEditingController();
  bool _isCancelling = false;

  final List<String> _cancellationReasons = [
    'Booked by mistake',
    'Provider was delayed / unavailable',
    'Problem resolved on its own',
    'Found lower price elsewhere',
    'Plans changed / Emergency',
  ];

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }

  Future<void> _performCancellation(String bookingId) async {
    setState(() => _isCancelling = true);
    try {
      final comments = _commentsController.text.trim();
      final fullReason = comments.isNotEmpty ? '$_selectedReason: $comments' : _selectedReason;
      await BookingService.instance.cancelBooking(bookingId, reason: fullReason);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking cancelled successfully'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isCancelling = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to cancel booking: $e'),
          backgroundColor: AppColors.errorDark,
        ),
      );
    }
  }

  void _showCancellationDialog(String bookingId) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('cancel_booking'.tr(context), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text('keep_booking'.tr(context), style: const TextStyle(color: AppColors.slate500, fontWeight: FontWeight.w700)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              _performCancellation(bookingId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('yes_cancel_now'.tr(context), style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    String? bId = widget.bookingId;
    if (bId == null && args is Map<String, dynamic>) {
      bId = args['booking_id'] as String? ?? args['bookingId'] as String?;
    }

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('cancel_booking_2'.tr(context),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Select Reason ──────────────────────────────────────
                Text('reason_for_cancellation'.tr(context), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                const SizedBox(height: 12),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: Column(
                    children: _cancellationReasons.map((reason) {
                      final isSelected = _selectedReason == reason;
                      return RadioListTile<String>(
                        title: Text(reason, style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: AppColors.slate900)),
                        value: reason,
                        groupValue: _selectedReason,
                        activeColor: AppColors.primary,
                        onChanged: (val) => setState(() => _selectedReason = val!),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Additional Comments ────────────────────────────────
                Text('additional_comments_optional'.tr(context), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: TextField(
                    controller: _commentsController,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 13, color: AppColors.slate900),
                    decoration: const InputDecoration(
                      hintText: 'Tell us how we can improve our service...',
                      hintStyle: TextStyle(fontSize: 12, color: AppColors.slate400),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      filled: false,
                    ),
                  ),
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),

          // ── Sticky Cancel Button ───────────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -4)),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: (_isCancelling || bId == null)
                      ? null
                      : () => _showCancellationDialog(bId!),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isCancelling
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text('confirm_cancellation'.tr(context), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
