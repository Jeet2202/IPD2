// File:
// lib/customer/system/system_status/system_status_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';

enum SystemState {
  maintenance,
  serverError,
  notFound,
  comingSoon,
  forceUpdate,
  sessionExpired,
  paymentFailed,
}

class SystemStatusScreen extends StatefulWidget {
  final SystemState initialState;

  const SystemStatusScreen({super.key, this.initialState = SystemState.maintenance});

  @override
  State<SystemStatusScreen> createState() => _SystemStatusScreenState();
}

class _SystemStatusScreenState extends State<SystemStatusScreen> {
  late SystemState _currentState;

  @override
  void initState() {
    super.initState();
    _currentState = widget.initialState;
  }

  Map<String, dynamic> _getStateConfig() {
    switch (_currentState) {
      case SystemState.maintenance:
        return {
          'icon': LucideIcons.hardHat,
          'color': AppColors.warningDark,
          'title': 'Scheduled Maintenance',
          'desc': 'Ally is currently undergoing scheduled platform upgrades to serve you better. We will be back online shortly!',
          'primary': 'Check Status',
          'secondary': 'Contact Support',
        };
      case SystemState.serverError:
        return {
          'icon': LucideIcons.server,
          'color': AppColors.error,
          'title': '500 • Server Error',
          'desc': 'Something went wrong on our end. Our technical team has been notified.',
          'primary': 'Try Again',
          'secondary': 'Go to Home',
        };
      case SystemState.notFound:
        return {
          'icon': LucideIcons.map,
          'color': AppColors.slate500,
          'title': '404 • Page Not Found',
          'desc': 'The page or service screen you are looking for doesn\'t exist or has been moved.',
          'primary': 'Back to Home',
          'secondary': null,
        };
      case SystemState.comingSoon:
        return {
          'icon': LucideIcons.sparkles,
          'color': AppColors.primary,
          'title': 'Coming Soon!',
          'desc': 'We are expanding our services to your locality very soon! Stay tuned for launch updates.',
          'primary': 'Notify Me',
          'secondary': 'Explore Other Services',
        };
      case SystemState.forceUpdate:
        return {
          'icon': Icons.system_update_rounded,
          'color': AppColors.green600,
          'title': 'App Update Required',
          'desc': 'A brand new version of Ally is available with enhanced safety features & faster technician dispatch.',
          'primary': 'Update Now',
          'secondary': null,
        };
      case SystemState.sessionExpired:
        return {
          'icon': LucideIcons.clock,
          'color': AppColors.accentSky,
          'title': 'Session Expired',
          'desc': 'Your security session has expired. Please log in again to manage your bookings.',
          'primary': 'Log In Now',
          'secondary': null,
        };
      case SystemState.paymentFailed:
        return {
          'icon': LucideIcons.creditCard,
          'color': AppColors.error,
          'title': 'Payment Failed',
          'desc': 'We were unable to charge your account. No money was deducted from your bank.',
          'primary': 'Retry Payment',
          'secondary': 'Change Payment Method',
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _getStateConfig();
    final iconColor = cfg['color'] as Color;

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('system_status_demo'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // ── State Selector Bar (For testing demo) ───────────────
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: SystemState.values.map((st) {
                    final isSel = _currentState == st;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(st.name),
                        selected: isSel,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(fontSize: 10, fontWeight: isSel ? FontWeight.w700 : FontWeight.w500, color: isSel ? Colors.white : AppColors.slate600),
                        onSelected: (_) => setState(() => _currentState = st),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const Spacer(),

              // ── Illustration Badge ──────────────────────────────────
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(cfg['icon'] as IconData, color: iconColor, size: 52),
              ),

              const SizedBox(height: 28),

              Text(
                cfg['title'] as String,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.slate900),
              ),

              const SizedBox(height: 8),

              Text(
                cfg['desc'] as String,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.slate500, height: 1.4),
              ),

              const Spacer(),

              // ── Primary Action ─────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(cfg['primary'] as String, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),

              if (cfg['secondary'] != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: TextButton(
                    onPressed: () {},
                    child: Text(cfg['secondary'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.slate500)),
                  ),
                ),
              ],

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
