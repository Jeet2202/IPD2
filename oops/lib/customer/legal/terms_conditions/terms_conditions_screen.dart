// File:
// lib/customer/legal/terms_conditions/terms_conditions_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';

class TermsConditionsScreen extends StatelessWidget {
  TermsConditionsScreen({super.key});

  final List<Map<String, String>> _terms = [
    {
      'title': '1. Acceptance of Terms & Platform Use',
      'body': 'By downloading, accessing, or using the Ally application, you agree to be bound by these legal terms. Ally acts as an intermediary platform connecting users with verified independent service professionals across India.',
    },
    {
      'title': '2. Diagnostic Inspection & Quotation Policy',
      'body': 'Customers opting for diagnostic inspections agree to pay the standard inspection fee of ₹99. If the customer accepts the repair quotation provided post-inspection, the inspection fee will be fully waived off against the final invoice.',
    },
    {
      'title': '3. Payments, Wallet Credits & Cancellations',
      'body': 'Payments can be made via UPI, cards, net banking, or Ally Wallet. Cancellations made prior to technician dispatch incur 0 cancellation penalty. Instant refunds are processed to your Ally Pay Wallet within 15 minutes.',
    },
    {
      'title': '4. 30-Day Service Warranty & Liability',
      'body': 'Services completed by verified technicians carry an official 30-day Ally warranty covering labor defects and verified spare parts replacements.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('terms_conditions'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: BouncingScrollPhysics(),
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primaryBorder),
                ),
                child: Row(
                  children: [
                    Icon(LucideIcons.gavel, color: AppColors.textPrimary),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ally_legal_agreement'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                          SizedBox(height: 2),
                          Text('last_updated_july_15_2026_2'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.textPrimary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              Column(
                children: _terms.map((term) {
                  return Container(
                    margin: EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.slate200),
                    ),
                    child: ExpansionTile(
                      title: Text(term['title']!, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                      childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        Text(term['body']!, style: TextStyle(fontSize: 13, color: AppColors.slate500, height: 1.5)),
                      ],
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(LucideIcons.circleCheck, size: 18),
                  label: Text('i_agree_accept_terms'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),

              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
