// File: lib/customer/quotations/quotation_comparison_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../models/quotation_model.dart';
import '../../l10n/app_translations.dart';

class QuotationComparisonScreen extends StatelessWidget {
  final String bookingNumber;
  final List<CustomerQuotationItem> quotations;

  const QuotationComparisonScreen({
    super.key,
    required this.bookingNumber,
    required this.quotations,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('quotation_comparison'.tr(context),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.slate900,
              ),
            ),
            Text(
              'Booking Ref: $bookingNumber',
              style: const TextStyle(fontSize: 11, color: AppColors.slate500),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryBorder),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.info, color: AppColors.textPrimary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Comparing ${quotations.length} professional quotations side-by-side.',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: quotations.map((item) => _buildComparisonColumn(context, item)).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComparisonColumn(BuildContext context, CustomerQuotationItem item) {
    final q = item.quotation;
    final w = item.worker;

    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Worker Profile Header
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary,
                backgroundImage: w.profilePhotoUrl != null ? NetworkImage(w.profilePhotoUrl!) : null,
                child: w.profilePhotoUrl == null
                    ? Text(
                        w.fullName.isNotEmpty ? w.fullName[0].toUpperCase() : 'W',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      w.fullName,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 14, color: AppColors.yellow500),
                        const SizedBox(width: 4),
                        Text(
                          '${w.rating.toStringAsFixed(1)} (${w.experienceYears.toStringAsFixed(0)} yrs)',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.slate500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),

          // Total Price Card
          Container(
            padding: const EdgeInsets.all(12),
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.slate900,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text('total_amount_2'.tr(context),
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white70),
                ),
                const SizedBox(height: 2),
                Text(
                  '₹${q.totalAmount.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.sky400),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Pricing Breakdown List
          _buildRow('Labour Cost', '₹${q.labourCost.toStringAsFixed(0)}'),
          _buildRow('Material Cost', '₹${q.materialCost.toStringAsFixed(0)}'),
          _buildRow('Inspection Charge', '₹${q.inspectionCharge.toStringAsFixed(0)}'),
          _buildRow('Additional Charges', '₹${q.additionalCharges.toStringAsFixed(0)}'),
          _buildRow('Taxes', '₹${q.taxAmount.toStringAsFixed(0)}'),
          _buildRow('Discount', '- ₹${q.discountAmount.toStringAsFixed(0)}', isDiscount: true),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Schedule & Duration
          _buildRow('Duration', q.estimatedDuration),
          _buildRow('Earliest Start', q.workStartDate ?? 'Immediate'),
          _buildRow('Valid Until', q.validityDate),

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Scope of Work
          Text('scope_of_work'.tr(context),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.slate600),
          ),
          const SizedBox(height: 4),
          Text(
            q.workDescription ?? 'Standard service procedures',
            style: const TextStyle(fontSize: 11, color: AppColors.slate500, height: 1.3),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.slate500),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isDiscount ? AppColors.successDark : AppColors.slate900,
            ),
          ),
        ],
      ),
    );
  }
}
