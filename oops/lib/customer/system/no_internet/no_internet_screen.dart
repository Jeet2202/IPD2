// File:
// lib/customer/system/no_internet/no_internet_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Spacer(),

              // ── Offline Illustration Placeholder ────────────────────
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(LucideIcons.wifiOff, color: AppColors.textPrimary, size: 56),
              ),

              SizedBox(height: 28),

              Text('no_internet_connection'.tr(context),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: AppColors.slate900),
              ),

              SizedBox(height: 8),

              Text('${'we_couldn'.tr(context)}t connect to Ally servers. Please check your cellular data or Wi-Fi network and try again.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.slate500, height: 1.4),
              ),

              SizedBox(height: 32),

              // ── Troubleshooting Checklist Card ───────────────────────
              Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  children: [
                    _TipItem(text: 'Check if Wi-Fi or Mobile Data is turned on'),
                    SizedBox(height: 8),
                    _TipItem(text: 'Ensure Airplane mode is disabled'),
                    SizedBox(height: 8),
                    _TipItem(text: 'Try restarting the Ally app'),
                  ],
                ),
              ),

              Spacer(),

              // ── Action Buttons ──────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: Icon(LucideIcons.refreshCw, size: 20),
                  label: Text('retry_connection'.tr(context), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),

              SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: TextButton(
                  onPressed: () {},
                  child: Text('open_network_settings'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate500)),
                ),
              ),

              SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipItem extends StatelessWidget {
  final String text;

  const _TipItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(LucideIcons.circleCheck, color: AppColors.green600, size: 18),
        SizedBox(width: 10),
        Expanded(
          child: Text(text, style: TextStyle(fontSize: 12, color: AppColors.slate600, fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
}
