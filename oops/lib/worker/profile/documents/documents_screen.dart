// File: lib/worker/profile/documents/documents_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';
import '../../../widgets/language_selector_widget.dart';

class WorkerDocumentsScreen extends StatelessWidget {
  const WorkerDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'document_manager'.tr(context),
          style: TextStyle(
            color: AppColors.slate900,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(LucideIcons.globe, color: AppColors.slate900),
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overall Status Banner
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.successSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.success.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(LucideIcons.badgeCheck,
                        color: AppColors.success, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'mandatory_docs_verified'.tr(context),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.emerald800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'account_active_clear'.tr(context),
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.emerald700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              Text(
                'uploaded_documents'.tr(context),
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.slate900,
                  letterSpacing: -0.4,
                ),
              ),
              SizedBox(height: 14),

              _buildDocumentCard(
                title: 'aadhaar_card'.tr(context),
                status: 'verified'.tr(context),
                date: '${'uploaded_on_prefix'.tr(context)}15 Jan 2026',
                icon: Icons.badge_rounded,
                isVerified: true,
              ),
              SizedBox(height: 12),
              _buildDocumentCard(
                title: 'pan_card'.tr(context),
                status: 'verified'.tr(context),
                date: '${'uploaded_on_prefix'.tr(context)}15 Jan 2026',
                icon: LucideIcons.creditCard,
                isVerified: true,
              ),
              SizedBox(height: 12),
              _buildDocumentCard(
                title: 'police_clearance'.tr(context),
                status: 'expires_in_45_days'.tr(context),
                date: '${'uploaded_on_prefix'.tr(context)}20 Feb 2026',
                icon: LucideIcons.shieldCheck,
                isVerified: false,
                isWarning: true,
              ),
              SizedBox(height: 12),
              _buildDocumentCard(
                title: 'iti_trade_cert'.tr(context),
                status: 'verified'.tr(context),
                date: '${'uploaded_on_prefix'.tr(context)}15 Jan 2026',
                icon: LucideIcons.award,
                isVerified: true,
              ),

              SizedBox(height: 24),

              // Upload New Document Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/worker/verification/kyc'),
                  icon: Icon(Icons.upload_file_rounded, size: 18),
                  label: Text('upload_additional_doc'.tr(context)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentCard({
    required String title,
    required String status,
    required String date,
    required IconData icon,
    bool isVerified = false,
    bool isWarning = false,
  }) {
    final statusColor = isVerified
        ? AppColors.success
        : (isWarning ? AppColors.warning : AppColors.slate500);

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate100, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: statusColor, size: 22),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate900,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.slate500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
