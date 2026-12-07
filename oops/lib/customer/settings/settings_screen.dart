// File: lib/customer/settings/settings_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../app/routes/app_routes.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../l10n/app_translations.dart';
import '../../widgets/app_loader.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _profileData;

  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _smsNotifications = true;

  final _changePwdFormKey = GlobalKey<FormState>();
  final _currentPwdController = TextEditingController();
  final _newPwdController = TextEditingController();
  final _confirmPwdController = TextEditingController();

  final _deleteFormKey = GlobalKey<FormState>();
  final _deletePasswordController = TextEditingController();

  bool _isActionLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final res = await AuthService.instance.fetchCustomerProfile();
      if (mounted) {
        setState(() {
          _profileData = res;
          final notifs = res['notification_preferences'] as Map<String, dynamic>?;
          if (notifs != null) {
            _pushNotifications = notifs['push'] as bool? ?? true;
            _emailNotifications = notifs['email'] as bool? ?? true;
            _smsNotifications = notifs['sms'] as bool? ?? true;
          }
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateNotificationPreferences() async {
    try {
      await AuthService.instance.updateCustomerProfile({
        'notification_preferences': {
          'push': _pushNotifications,
          'email': _emailNotifications,
          'sms': _smsNotifications,
        },
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('preferences_updated'.tr(context)), backgroundColor: AppColors.green600),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update preferences: $e'), backgroundColor: AppColors.errorDark),
        );
      }
    }
  }

  void _showChangePasswordDialog() {
    _currentPwdController.clear();
    _newPwdController.clear();
    _confirmPwdController.clear();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text('change_password'.tr(context), style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            content: Form(
              key: _changePwdFormKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _currentPwdController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Current Password',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                    SizedBox(height: 14),
                    TextFormField(
                      controller: _newPwdController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'New Password',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) {
                        if (v == null || v.length < 8) return 'Min 8 characters required';
                        return null;
                      },
                    ),
                    SizedBox(height: 14),
                    TextFormField(
                      controller: _confirmPwdController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Confirm New Password',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) {
                        if (v != _newPwdController.text) return 'Passwords do not match';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('cancel'.tr(context), style: TextStyle(color: AppColors.slate500)),
              ),
              ElevatedButton(
                onPressed: _isActionLoading
                    ? null
                    : () async {
                        if (!_changePwdFormKey.currentState!.validate()) return;
                        setDialogState(() => _isActionLoading = true);
                        try {
                          await AuthService.instance.changePassword(
                            currentPassword: _currentPwdController.text,
                            newPassword: _newPwdController.text,
                          );
                          if (mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('password_changed_successfully_please_log'.tr(context)),
                                backgroundColor: AppColors.green600,
                              ),
                            );
                            Navigator.pushNamedAndRemoveUntil(context, AppRoutes.customerLogin, (r) => false);
                          }
                        } on ApiException catch (e) {
                          setDialogState(() => _isActionLoading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.message), backgroundColor: AppColors.errorDark),
                          );
                        } catch (e) {
                          setDialogState(() => _isActionLoading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.errorDark),
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isActionLoading
                    ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text('update_password'.tr(context)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showLogoutAllDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('logout_all_devices'.tr(context), style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text('are_you_sure_you_want_3'.tr(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('cancel'.tr(context), style: TextStyle(color: AppColors.slate500)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService.instance.logoutAll();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('logged_out_from_all_devices'.tr(context)), backgroundColor: AppColors.green600),
                );
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.customerLogin, (r) => false);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorDark,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('logout_all'.tr(context)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    _deletePasswordController.clear();
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                Icon(LucideIcons.triangleAlert, color: AppColors.error),
                SizedBox(width: 8),
                Text('delete_account'.tr(context), style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.error)),
              ],
            ),
            content: Form(
              key: _deleteFormKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('this_action_is_permanent_and'.tr(context),
                    style: TextStyle(fontSize: 13, color: AppColors.slate600),
                  ),
                  SizedBox(height: 16),
                  Text('enter_your_password_to_confirm'.tr(context), style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.slate900)),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _deletePasswordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: 'Current Password',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) => (v == null || v.isEmpty) ? 'Password is required' : null,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('cancel'.tr(context), style: TextStyle(color: AppColors.slate500)),
              ),
              ElevatedButton(
                onPressed: _isActionLoading
                    ? null
                    : () async {
                        if (!_deleteFormKey.currentState!.validate()) return;
                        setDialogState(() => _isActionLoading = true);
                        try {
                          await AuthService.instance.deleteAccount(_deletePasswordController.text);
                          if (mounted) {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('account_permanently_deleted'.tr(context)), backgroundColor: AppColors.green600),
                            );
                            Navigator.pushNamedAndRemoveUntil(context, AppRoutes.customerLogin, (r) => false);
                          }
                        } on ApiException catch (e) {
                          setDialogState(() => _isActionLoading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(e.message), backgroundColor: AppColors.errorDark),
                          );
                        } catch (e) {
                          setDialogState(() => _isActionLoading = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Account deletion failed: $e'), backgroundColor: AppColors.errorDark),
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isActionLoading
                    ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text('permanently_delete'.tr(context)),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _currentPwdController.dispose();
    _newPwdController.dispose();
    _confirmPwdController.dispose();
    _deletePasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = _profileData;
    final fullName = (data?['full_name'] as String?) ?? 'Customer';
    final email = (data?['email'] as String?) ?? '';
    final phone = (data?['phone'] as String?) ?? '';
    final photoUrl = data?['profile_photo_url'] as String?;
    final completion = (data?['profile_completion_percentage'] as num?)?.toInt() ?? 0;

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('settings_account'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isLoading
            ? const AppLoader()
            : SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── ACCOUNT SECTION ─────────────────────────────────────
              Text('account_information'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.slate400)),
              SizedBox(height: 10),

              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.primaryTint,
                          backgroundImage: (photoUrl != null && photoUrl.isNotEmpty) ? NetworkImage(photoUrl) : null,
                          child: (photoUrl == null || photoUrl.isEmpty)
                              ? Icon(LucideIcons.user, size: 32, color: AppColors.primary)
                              : null,
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(fullName, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.slate900)),
                              SizedBox(height: 2),
                              Text(email, style: TextStyle(fontSize: 12, color: AppColors.slate500)),
                              Text(phone, style: TextStyle(fontSize: 12, color: AppColors.slate500)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14),
                    Divider(color: AppColors.slate100, height: 1),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Profile Completion: $completion%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.customerProfile),
                          child: Text('view_full_profile'.tr(context)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── SECURITY SECTION ────────────────────────────────────
              Text('security_sessions'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.slate400)),
              SizedBox(height: 10),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  children: [
                    _SettingTile(
                      icon: LucideIcons.lockKeyhole,
                      title: 'Change Password',
                      subtitle: 'Update your login password',
                      onTap: _showChangePasswordDialog,
                    ),
                    Divider(color: AppColors.slate100, height: 1),
                    _SettingTile(
                      icon: LucideIcons.smartphone,
                      title: 'Logout All Devices',
                      subtitle: 'Revoke active sessions across all devices',
                      onTap: _showLogoutAllDialog,
                    ),
                    Divider(color: AppColors.slate100, height: 1),
                    _SettingTile(
                      icon: LucideIcons.logOut,
                      title: 'Logout Current Session',
                      subtitle: 'Sign out from this device',
                      isRed: true,
                      onTap: () async {
                        await AuthService.instance.logout();
                        if (mounted) {
                          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.customerLogin, (r) => false);
                        }
                      },
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── PREFERENCES SECTION ──────────────────────────────────
              Text('app_preferences'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.slate400)),
              SizedBox(height: 10),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text('push_notifications'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      value: _pushNotifications,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) {
                        setState(() => _pushNotifications = val);
                        _updateNotificationPreferences();
                      },
                    ),
                    Divider(color: AppColors.slate100, height: 1),
                    SwitchListTile(
                      title: Text('email_alerts'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      value: _emailNotifications,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) {
                        setState(() => _emailNotifications = val);
                        _updateNotificationPreferences();
                      },
                    ),
                    Divider(color: AppColors.slate100, height: 1),
                    SwitchListTile(
                      title: Text('sms_updates'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      value: _smsNotifications,
                      activeThumbColor: AppColors.primary,
                      onChanged: (val) {
                        setState(() => _smsNotifications = val);
                        _updateNotificationPreferences();
                      },
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── SUPPORT & LEGAL SECTION ─────────────────────────────
              Text('support_legal'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.slate400)),
              SizedBox(height: 10),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  children: [
                    _SettingTile(
                      icon: LucideIcons.circleHelp,
                      title: 'Help & Support Center',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.helpSupport),
                    ),
                    Divider(color: AppColors.slate100, height: 1),
                    _SettingTile(
                      icon: LucideIcons.scrollText,
                      title: 'Privacy Policy',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.privacyPolicy),
                    ),
                    Divider(color: AppColors.slate100, height: 1),
                    _SettingTile(
                      icon: LucideIcons.fileText,
                      title: 'Terms & Conditions',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.termsConditions),
                    ),
                    Divider(color: AppColors.slate100, height: 1),
                    _SettingTile(
                      icon: LucideIcons.info,
                      title: 'About Ally',
                      subtitle: 'Version 1.0.0 (Build 2026.08)',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.aboutUs),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── DANGER ZONE ──────────────────────────────────────────
              Text('danger_zone'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.error)),
              SizedBox(height: 10),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.red300),
                ),
                child: _SettingTile(
                  icon: LucideIcons.trash2,
                  title: 'Delete Account',
                  subtitle: 'Permanently remove your account & all data',
                  isRed: true,
                  onTap: _showDeleteAccountDialog,
                ),
              ),

              SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool isRed;

  const _SettingTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.isRed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        leading: Icon(icon, color: isRed ? AppColors.error : AppColors.primary),
        title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isRed ? AppColors.error : AppColors.slate900)),
        subtitle: subtitle != null ? Text(subtitle!, style: TextStyle(fontSize: 12, color: AppColors.slate500)) : null,
        trailing: Icon(LucideIcons.chevronRight, color: AppColors.slate400),
        onTap: onTap,
      ),
    );
  }
}
