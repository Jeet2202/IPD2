// File:
// lib/customer/legal/privacy_policy/privacy_policy_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  PrivacyPolicyScreen({super.key});

  final List<Map<String, String>> _privacySections = [
    {
      'title': '1. Information We Collect',
      'body': 'We collect profile details (name, email, verified phone number), GPS location data to assign nearby technicians, diagnostic photos/videos uploaded for inspection, and payment transaction tokens.',
    },
    {
      'title': '2. How We Use Your Data',
      'body': 'Your data is strictly utilized to match you with nearby service professionals, process secure digital payments, dispatch emergency safety assistance, and provide service updates via WhatsApp/SMS.',
    },
    {
      'title': '3. Data Security & Storage',
      'body': 'All user data is encrypted in transit and at rest using bank-grade AES-256 bit encryption standards. We never sell your personal contact information to third-party telemarketers.',
    },
    {
      'title': '4. Data Retention & Deletion Rights',
      'body': 'You retain total control over your personal data. You may request complete account data deletion or download your activity history directly from the Privacy & Security settings screen at any time.',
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
        title: Text('privacy_policy'.tr(context),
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
                  color: AppColors.green100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.green300),
                ),
                child: Row(
                  children: [
                    Icon(LucideIcons.shield, color: AppColors.green600),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('your_privacy_is_protected'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.green900)),
                          SizedBox(height: 2),
                          Text('last_updated_july_15_2026'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.green700)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              Column(
                children: _privacySections.map((sec) {
                  return Container(
                    margin: EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.slate200),
                    ),
                    child: ExpansionTile(
                      title: Text(sec['title']!, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                      childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        Text(sec['body']!, style: TextStyle(fontSize: 13, color: AppColors.slate500, height: 1.5)),
                      ],
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: Icon(LucideIcons.download, size: 18),
                  label: Text('download_policy_pdf'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.primary),
                    foregroundColor: AppColors.textPrimary,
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
