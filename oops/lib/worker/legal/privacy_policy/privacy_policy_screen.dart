// File: lib/worker/legal/privacy_policy/privacy_policy_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';
import '../../../widgets/language_selector_widget.dart';

class WorkerPrivacyPolicyScreen extends StatelessWidget {
  const WorkerPrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'worker_privacy_policy'.tr(context),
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
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          Icon(LucideIcons.shield,
                              color: AppColors.primary, size: 20),
                          SizedBox(width: 10),
                          Text(
                            'data_protection_compliant'.tr(context),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24),

                    _buildPolicySection(
                      title: 'policy1_title'.tr(context),
                      content: 'policy1_content'.tr(context),
                    ),
                    _buildPolicySection(
                      title: 'policy2_title'.tr(context),
                      content: 'policy2_content'.tr(context),
                    ),
                    _buildPolicySection(
                      title: 'policy3_title'.tr(context),
                      content: 'policy3_content'.tr(context),
                    ),
                    _buildPolicySection(
                      title: 'policy4_title'.tr(context),
                      content: 'policy4_content'.tr(context),
                    ),

                    SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom Policy Download Bar
            Container(
              padding: EdgeInsets.fromLTRB(24, 14, 24, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: AppColors.slate100, width: 1.5),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('downloading_privacy_pdf'.tr(context)),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                  icon: Icon(LucideIcons.download, size: 18),
                  label: Text('download_full_policy_pdf'.tr(context)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicySection({required String title, required String content}) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.slate50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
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
          SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.slate600,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
