import 'package:oops/widgets/lucide_3d.dart';
import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../l10n/app_translations.dart';
import '../services/language_service.dart';
import '../services/voice_summary_service.dart';

/// Large, label-first "listen" card for workers who prefer audio to reading.
/// Uses the same [VoiceSummaryService] as the small app-bar speaker button, so
/// the spoken summary and the app language are unchanged.
class WorkerVoiceBigButton extends StatefulWidget {
  final String screenName;
  final Map<String, dynamic> Function() getScreenData;

  const WorkerVoiceBigButton({
    super.key,
    required this.screenName,
    required this.getScreenData,
  });

  @override
  State<WorkerVoiceBigButton> createState() => _WorkerVoiceBigButtonState();
}

class _WorkerVoiceBigButtonState extends State<WorkerVoiceBigButton> {
  final _service = VoiceSummaryService.instance;

  @override
  void initState() {
    super.initState();
    _service.state.addListener(_onState);
  }

  @override
  void dispose() {
    _service.state.removeListener(_onState);
    super.dispose();
  }

  void _onState() {
    if (!mounted) return;
    setState(() {});
    if (_service.state.value == VoiceSummaryState.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          // Plain, friendly wording: the technical error stays in the logs.
          content: Row(
            children: [
              const Icon(Icons.volume_off_rounded, color: Colors.white, size: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'voice_unavailable'.tr(context),
                  style: const TextStyle(fontSize: 16, height: 1.3),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.slate900,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _onTap() async {
    final s = _service.state.value;
    if (s == VoiceSummaryState.speaking) {
      await _service.stop();
      return;
    }
    if (s == VoiceSummaryState.loading) return;
    await _service.speak(
      screenName: widget.screenName,
      screenData: widget.getScreenData(),
      appLanguageCode: LanguageService.instance.currentLanguageCode,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _service.state.value;
    final speaking = s == VoiceSummaryState.speaking;
    final loading = s == VoiceSummaryState.loading;
    final label = speaking ? 'listen_stop'.tr(context) : 'listen_tap'.tr(context);

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: _onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: speaking ? AppColors.warningSurface : AppColors.slate100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: speaking || loading ? AppColors.slate900 : Colors.white,
                  shape: BoxShape.circle,
                ),
                child: loading
                    ? const Padding(
                        padding: EdgeInsets.all(13),
                        child: CircularProgressIndicator(
                            strokeWidth: 3, color: Colors.white),
                      )
                    : speaking
                        ? const Icon(Icons.stop_rounded,
                            size: 24, color: Colors.white)
                        : Padding(
                            padding: const EdgeInsets.all(9),
                            child: Lucide3D.asset(
                                'assets/icons/doodle/speaker_high_volume.png'),
                          ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.slate900,
                    fontSize: 16,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
