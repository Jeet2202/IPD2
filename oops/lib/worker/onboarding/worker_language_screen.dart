// File: lib/worker/onboarding/worker_language_screen.dart
//
// First-launch language choice for workers. Big native-script tiles, one tap
// to choose and continue. Titles are shown in all three languages because the
// worker has not picked one yet.

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/theme/app_colors.dart';
import '../../services/language_service.dart';

class WorkerLanguageScreen extends StatelessWidget {
  const WorkerLanguageScreen({super.key});

  /// True once the person has picked a language (saved by LanguageService).
  static Future<bool> hasChosen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('selected_app_language') != null;
  }

  Future<void> _pick(BuildContext context, String code) async {
    await LanguageService.instance.changeLanguage(code);
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/worker/onboarding/1');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(LucideIcons.languages,
                    size: 32, color: AppColors.primary),
              ),
              const SizedBox(height: 24),
              const Text(
                'अपनी भाषा चुनें',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.slate900),
              ),
              const SizedBox(height: 4),
              const Text(
                'तुमची भाषा निवडा',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate700),
              ),
              const SizedBox(height: 4),
              const Text(
                'Choose your language',
                style: TextStyle(fontSize: 18, color: AppColors.slate500),
              ),
              const SizedBox(height: 28),
              _tile(context, 'hi', 'हिंदी', 'Hindi'),
              const SizedBox(height: 14),
              _tile(context, 'mr', 'मराठी', 'Marathi'),
              const SizedBox(height: 14),
              _tile(context, 'en', 'English', 'English'),
              const Spacer(),
              Center(
                child: Text(
                  'हिंदी · मराठी · English',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.slate400),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, String code, String title, String sub) {
    return Material(
      color: AppColors.slate50,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _pick(context, code),
        child: Container(
          height: 84,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.slate200, width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.slate900)),
                    if (sub != title)
                      Text(sub,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.slate500)),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronRight,
                  color: AppColors.primary, size: 28),
            ],
          ),
        ),
      ),
    );
  }
}
