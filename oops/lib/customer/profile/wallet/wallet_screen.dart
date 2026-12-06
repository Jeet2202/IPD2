// File:
// lib/customer/profile/wallet/wallet_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';

class WalletScreen extends StatelessWidget {
  WalletScreen({super.key});

  final List<Map<String, dynamic>> _transactions = [
    {
      'title': 'Inspection Fee Refund',
      'sub': 'Refund for #INS-49210 • 30 Jul 2026',
      'amount': '+₹99.00',
      'isCredit': true,
    },
    {
      'title': 'AC Servicing Booking',
      'sub': 'Payment for #BK-90214 • 28 Jul 2026',
      'amount': '-₹899.00',
      'isCredit': false,
    },
    {
      'title': 'Referral Reward Credit',
      'sub': 'Referred Amit Kumar • 20 Jul 2026',
      'amount': '+₹200.00',
      'isCredit': true,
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
        title: Text('ally_wallet'.tr(context),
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
              // ── Wallet Hero Card ────────────────────────────────────
              Container(
                padding: EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: AppColors.black10, blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('total_wallet_balance'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryTint)),
                        Icon(LucideIcons.wallet, color: Colors.white, size: 28),
                      ],
                    ),
                    SizedBox(height: 6),
                    Text('145000'.tr(context), style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white)),
                    SizedBox(height: 16),
                    Divider(color: Colors.white24, height: 1),
                    SizedBox(height: 14),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('cashback_won'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.primaryTint)),
                            SizedBox(height: 2),
                            Text('35000'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('referral_earnings'.tr(context), style: TextStyle(fontSize: 11, color: AppColors.primaryTint)),
                            SizedBox(height: 2),
                            Text('20000'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // ── Action Buttons ──────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('opening_payment_gateway_to_add'.tr(context)),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      },
                      icon: Icon(LucideIcons.plus, size: 18),
                      label: Text('top_up_wallet'.tr(context), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('withdrawal_request_of_1000_initiated'.tr(context)),
                            backgroundColor: AppColors.slate900,
                          ),
                        );
                      },
                      icon: Icon(LucideIcons.arrowUpRight, size: 18),
                      label: Text('withdraw'.tr(context), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: AppColors.slate300),
                        foregroundColor: AppColors.slate900,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 28),

              // ── Transactions List ───────────────────────────────────
              Text('recent_transactions'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
              SizedBox(height: 12),

              Column(
                children: _transactions.map((tx) {
                  final isCredit = tx['isCredit'] as bool;
                  return Container(
                    margin: EdgeInsets.only(bottom: 12),
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.slate200),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isCredit ? AppColors.green100 : AppColors.red50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isCredit ? Icons.south_west_rounded : LucideIcons.arrowUpRight,
                            color: isCredit ? AppColors.green600 : AppColors.error,
                            size: 18,
                          ),
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(tx['title'] as String, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                              SizedBox(height: 2),
                              Text(tx['sub'] as String, style: TextStyle(fontSize: 11, color: AppColors.slate500)),
                            ],
                          ),
                        ),
                        Text(
                          tx['amount'] as String,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isCredit ? AppColors.green600 : AppColors.slate900,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
