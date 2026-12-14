// File:
// lib/customer/refer_earn/refer_earn_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_translations.dart';

class ReferEarnScreen extends StatelessWidget {
  const ReferEarnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('refer_earn'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(20.0),
          child: Column(
            children: [
              // ── Hero Banner ──────────────────────────────────────────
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
                  children: [
                    Icon(LucideIcons.gift, color: Colors.white, size: 48),
                    SizedBox(height: 12),
                    Text('earn_200_for_every_friend'.tr(context),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                    SizedBox(height: 6),
                    Text('share_your_code_with_friends'.tr(context),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.sky100, height: 1.4),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── Referral Code Box ────────────────────────────────────
              Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('your_referral_code'.tr(context), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.slate400)),
                        SizedBox(height: 4),
                        Text('kaamrahul99'.tr(context), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.slate900, letterSpacing: 0.2)),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Referral code "KAAM-RAHUL99" copied to clipboard!'),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      },
                      icon: Icon(LucideIcons.copy, size: 16),
                      label: Text('copy_code'.tr(context)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primarySurface,
                        foregroundColor: AppColors.textPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── Earnings Summary ──────────────────────────────────────
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _RefStat(title: 'Total Earned', val: '₹600'),
                    _RefStat(title: 'Successful Refers', val: '3 Friends'),
                    _RefStat(title: 'Pending', val: '1 Friend'),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── How It Works ─────────────────────────────────────────
              Align(
                alignment: Alignment.centerLeft,
                child: Text('how_it_works'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
              ),
              SizedBox(height: 14),

              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  children: [
                    _StepRow(num: '1', title: 'Invite Your Friends', desc: 'Share your code or direct invite link.'),
                    SizedBox(height: 16),
                    _StepRow(num: '2', title: 'Friend Books a Service', desc: 'They get ₹100 instant discount on 1st booking.'),
                    SizedBox(height: 16),
                    _StepRow(num: '3', title: 'Get ₹200 Wallet Cash', desc: 'Credited directly to your wallet after completion.'),
                  ],
                ),
              ),

              SizedBox(height: 28),

              // ── Share Button ────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('sharing_ally_invite_link'.tr(context)),
                        backgroundColor: AppColors.green600,
                      ),
                    );
                  },
                  icon: Icon(LucideIcons.share2, size: 20),
                  label: Text('invite_friends_now'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green600,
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

class _RefStat extends StatelessWidget {
  final String title;
  final String val;

  const _RefStat({required this.title, required this.val});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        SizedBox(height: 2),
        Text(title, style: TextStyle(fontSize: 11, color: AppColors.slate500)),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  final String num;
  final String title;
  final String desc;

  const _StepRow({required this.num, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: AppColors.primaryTint,
          child: Text(num, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        ),
        SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.slate900)),
              SizedBox(height: 2),
              Text(desc, style: TextStyle(fontSize: 11, color: AppColors.slate500)),
            ],
          ),
        ),
      ],
    );
  }
}
