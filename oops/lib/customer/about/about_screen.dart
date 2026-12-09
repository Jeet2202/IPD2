// File:
// lib/customer/about/about_screen.dart

import '../../widgets/ally_logo.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_translations.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('about_ally'.tr(context),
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
              // ── App Brand Header ─────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    AllyLogo(size: 90),
                    SizedBox(height: 14),
                    SizedBox(height: 2),
                    Text('bridging_skill_service_across_india'.tr(context), style: TextStyle(fontSize: 12, color: AppColors.slate500, fontWeight: FontWeight.w600)),
                    SizedBox(height: 6),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(10)),
                      child: Text('version_240_build_9021'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 28),

              // ── Mission Statement ────────────────────────────────────
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(LucideIcons.target, color: AppColors.textPrimary, size: 22),
                        SizedBox(width: 10),
                        Text('our_mission'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text('ally_is_indias_premier'.tr(context),
                      style: const TextStyle(fontSize: 13, color: AppColors.slate500, height: 1.5),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24),

              // ── Platform Statistics ──────────────────────────────────
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  _StatBox(val: '50,000+', title: 'Happy Customers'),
                  _StatBox(val: '10,000+', title: 'Verified Pros'),
                  _StatBox(val: '25+', title: 'Cities Served'),
                  _StatBox(val: '150,000+', title: 'Completed Jobs'),
                ],
              ),

              SizedBox(height: 28),

              // ── Rating & Sharing Buttons ─────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.star_rounded, size: 18),
                      label: Text('rate_on_play_store'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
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
                      onPressed: () {},
                      icon: Icon(LucideIcons.share2, size: 18),
                      label: Text('share_app'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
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

              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String val;
  final String title;

  const _StatBox({required this.val, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(val, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 11, color: AppColors.slate500, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
