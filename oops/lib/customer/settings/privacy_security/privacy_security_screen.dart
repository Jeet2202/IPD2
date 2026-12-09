// File:
// lib/customer/settings/privacy_security/privacy_security_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _biometricEnabled = true;
  bool _twoFactorEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('privacy_security'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Security Health Score ─────────────────────────────────
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.green100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.green300),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.green600, shape: BoxShape.circle),
                      child: Icon(LucideIcons.shield, color: Colors.white, size: 24),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('security_health_95'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.green900)),
                          SizedBox(height: 2),
                          Text('your_account_is_highly_secure'.tr(context), style: TextStyle(fontSize: 12, color: AppColors.green700)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── Security Toggles ─────────────────────────────────────
              Text('account_protection'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.slate400)),
              SizedBox(height: 10),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(LucideIcons.fingerprint, color: AppColors.textPrimary, size: 22),
                      title: Text('biometric_login'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                      subtitle: Text('unlock_app_using_face_id'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.slate500)),
                      trailing: Switch(
                        value: _biometricEnabled,
                        onChanged: (val) => setState(() => _biometricEnabled = val),
                      ),
                    ),
                    Divider(color: AppColors.slate100, height: 1),
                    ListTile(
                      leading: Icon(Icons.phonelink_lock_rounded, color: AppColors.textPrimary, size: 22),
                      title: Text('twofactor_authentication_2fa'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                      subtitle: Text('otp_required_for_login_on'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.slate500)),
                      trailing: Switch(
                        value: _twoFactorEnabled,
                        onChanged: (val) => setState(() => _twoFactorEnabled = val),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── Active Sessions ──────────────────────────────────────
              Text('active_loggedin_devices'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.slate400)),
              SizedBox(height: 10),

              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.phone_iphone_rounded, color: AppColors.textPrimary, size: 28),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('iphone_15_pro_this_device'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                          SizedBox(height: 2),
                          Text('bengaluru_india_active_now'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.green600, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Text('revoke'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.error)),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── Data & Privacy Control ───────────────────────────────
              Text('data_privacy_control'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.slate400)),
              SizedBox(height: 10),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(LucideIcons.download, color: AppColors.textPrimary, size: 22),
                      title: Text('download_my_data'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                      subtitle: Text('request_a_copy_of_your'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.slate500)),
                      onTap: () {},
                    ),
                    Divider(color: AppColors.slate100, height: 1),
                    ListTile(
                      leading: Icon(LucideIcons.history, color: AppColors.textPrimary, size: 22),
                      title: Text('clear_search_browsing_history'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                      onTap: () {},
                    ),
                  ],
                ),
              ),

              SizedBox(height: 28),

              // ── Delete Account Section ───────────────────────────────
              Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.red50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.red300),
                ),
                child: Row(
                  children: [
                    Icon(LucideIcons.trash2, color: AppColors.error, size: 28),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('delete_account_permanently'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.red800)),
                          SizedBox(height: 2),
                          Text('irreversibly_delete_your_profile_booking'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.red900)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Text('delete'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.error)),
                    ),
                  ],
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
