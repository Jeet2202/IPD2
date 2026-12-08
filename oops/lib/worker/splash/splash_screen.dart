// File: lib/worker/splash/splash_screen.dart

import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../utils/token_storage.dart';
import '../../widgets/ally_logo.dart';
import '../onboarding/worker_language_screen.dart';

class WorkerSplashScreen extends StatefulWidget {
  const WorkerSplashScreen({super.key});

  @override
  State<WorkerSplashScreen> createState() => _WorkerSplashScreenState();
}

class _WorkerSplashScreenState extends State<WorkerSplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();

    // Auto-login session persistence check for Partner app
    Future.delayed(const Duration(milliseconds: 1800), () async {
      if (!mounted) return;
      if (TokenStorage.hasToken) {
        try {
          final user = await AuthService.instance.getMe();
          if (!mounted) return;
          if (user.role == 'worker') {
            Navigator.pushReplacementNamed(context, '/worker/dashboard');
          } else {
            Navigator.pushReplacementNamed(context, '/worker/auth/login');
          }
          return;
        } catch (_) {
          TokenStorage.clear();
        }
      }
      final chosen = await WorkerLanguageScreen.hasChosen();
      if (mounted) {
        Navigator.pushReplacementNamed(
            context, chosen ? '/worker/onboarding/1' : '/worker/language');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: _scaleAnim,
                    child: const AllyLogo(size: 92),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Ally',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Partner',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Earn More • Grow Your Business',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 44,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AllyLoader(size: 34),
                  SizedBox(height: 16),
                  Text(
                    'v 1.0.0 Partner',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textHint,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
