// File: lib/worker/authentication/forgot_password/forgot_password_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../services/api_service.dart';
import '../../../services/auth_service.dart';
import '../../../l10n/app_translations.dart';
import '../../../widgets/language_selector_widget.dart';

class WorkerForgotPasswordScreen extends StatefulWidget {
  const WorkerForgotPasswordScreen({super.key});

  @override
  State<WorkerForgotPasswordScreen> createState() => _WorkerForgotPasswordScreenState();
}

class _WorkerForgotPasswordScreenState extends State<WorkerForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtr = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailCtr.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailCtr.text.trim();

    setState(() => _loading = true);

    try {
      await AuthService.instance.forgotPassword(email);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('password_reset_code_sent'.tr(context).replaceAll('{email}', email)),
          backgroundColor: AppColors.primary,
        ),
      );

      Navigator.of(context).pushNamed(
        '/worker/auth/otp',
        arguments: {'email': email, 'purpose': 'password_reset'},
      );
    } catch (e) {
      if (!mounted) return;
      final msg = e is ApiException ? e.message : '${'request_failed'.tr(context)}: $e';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.errorDark),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          IconButton(
            icon: Icon(LucideIcons.globe, color: AppColors.slate900),
            onPressed: () => LanguageSelectorWidget.show(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24.0),
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 12),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black10,
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    LucideIcons.lockKeyhole,
                    size: 38,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 20),
                Text(
                  'partner_forgot_password'.tr(context),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.slate900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'enter_registered_email'.tr(context),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.slate500, fontSize: 14),
                ),
                SizedBox(height: 32),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'email_address'.tr(context),
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.slate700),
                  ),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _emailCtr,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    hintText: 'email_example'.tr(context),
                    hintStyle: TextStyle(fontSize: 14, color: AppColors.slate400),
                    prefixIcon: Icon(LucideIcons.mail, color: AppColors.slate400, size: 20),
                    filled: true,
                    fillColor: AppColors.slate50,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: AppColors.slate200, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: AppColors.primary, width: 1.5),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'email_required'.tr(context);
                    if (!v.contains('@') || !v.contains('.')) return 'enter_valid_email'.tr(context);
                    return null;
                  },
                ),
                SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _loading
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : Text(
                            'send_reset_otp'.tr(context),
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
