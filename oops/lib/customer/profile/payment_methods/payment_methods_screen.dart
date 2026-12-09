// File:
// lib/customer/profile/payment_methods/payment_methods_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../l10n/app_translations.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  String _preferredMethod = 'Ally Wallet';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('payment_methods'.tr(context),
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
              // ── Ally Wallet Banner ───────────────────────────────
              Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: AppColors.black10, blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ally_pay_wallet'.tr(context), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primaryTint)),
                        SizedBox(height: 4),
                        Text('145000'.tr(context), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
                        SizedBox(height: 2),
                        Text('instant_1click_checkout'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.sky100)),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, AppRoutes.customerWallet),
                      style: ElevatedButton.styleFrom(                        foregroundColor: AppColors.textPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('top_up'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 28),

              // ── Saved UPI ───────────────────────────────────────────
              Text('saved_upi_handles'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
              SizedBox(height: 12),

              _PaymentTile(
                icon: LucideIcons.landmark,
                title: 'Google Pay',
                subtitle: 'rahul.sharma@okaxis',
                isSelected: _preferredMethod == 'gpay',
                onTap: () => setState(() => _preferredMethod = 'gpay'),
              ),
              SizedBox(height: 10),
              _PaymentTile(
                icon: Icons.mobile_friendly_rounded,
                title: 'PhonePe',
                subtitle: '9876543210@ybl',
                isSelected: _preferredMethod == 'phonepe',
                onTap: () => setState(() => _preferredMethod = 'phonepe'),
              ),

              SizedBox(height: 24),

              // ── Saved Cards ─────────────────────────────────────────
              Text('saved_cards'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
              SizedBox(height: 12),

              _PaymentTile(
                icon: LucideIcons.creditCard,
                title: 'HDFC Regalia Credit Card',
                subtitle: '•••• •••• •••• 4920 • Exp 08/28',
                isSelected: _preferredMethod == 'hdfc',
                onTap: () => setState(() => _preferredMethod = 'hdfc'),
              ),

              SizedBox(height: 24),

              // ── Add New Option ──────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('add_payment_method_dialog_opened'.tr(context))),
                    );
                  },
                  icon: Icon(LucideIcons.plus, size: 20),
                  label: Text('add_new_card_or_upi'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: BorderSide(color: AppColors.primary),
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

class _PaymentTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.primary : AppColors.slate200, width: isSelected ? 2 : 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textPrimary, size: 24),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                  SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: AppColors.slate500)),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: isSelected ? AppColors.primary : AppColors.slate300,
            ),
          ],
        ),
      ),
    );
  }
}
