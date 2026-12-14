// File: lib/worker/work/worker_complete_job_dialog.dart
//
// Dialog allowing workers to submit completion notes, work summary,
// and optionally attach photo URLs before marking a job complete.

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_translations.dart';

class WorkerCompleteJobDialog extends StatefulWidget {
  final Future<void> Function(String? notes, String? summary) onConfirm;

  const WorkerCompleteJobDialog({super.key, required this.onConfirm});

  static Future<void> show(
    BuildContext context, {
    required Future<void> Function(String? notes, String? summary) onConfirm,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WorkerCompleteJobDialog(onConfirm: onConfirm),
    );
  }

  @override
  State<WorkerCompleteJobDialog> createState() => _WorkerCompleteJobDialogState();
}

class _WorkerCompleteJobDialogState extends State<WorkerCompleteJobDialog> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _summaryController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _notesController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      await widget.onConfirm(
        _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        _summaryController.text.trim().isEmpty ? null : _summaryController.text.trim(),
      );
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  bool _showNote = false;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      margin: EdgeInsets.only(bottom: bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.slate300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 72,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.teal50,
                  shape: BoxShape.circle,
                ),
                child: Icon(LucideIcons.circleCheck,
                    color: AppColors.teal700, size: 40),
              ),
              const SizedBox(height: 14),
              Text(
                'wcj_title'.tr(context),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: AppColors.slate900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'wcj_sub'.tr(context),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: AppColors.slate500),
              ),
              const SizedBox(height: 20),

              // Optional note, hidden until asked for (nobody has to type).
              if (_showNote) ...[
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'wcj_note_hint'.tr(context),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          BorderSide(color: AppColors.teal600, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ] else
                TextButton.icon(
                  onPressed: () => setState(() => _showNote = true),
                  icon: const Icon(LucideIcons.pencil, size: 18),
                  label: Text('wcj_add_note'.tr(context)),
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.slate500),
                ),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white),
                        )
                      : const Icon(LucideIcons.check, size: 26),
                  label: Text(
                    _isSubmitting
                        ? 'wcj_sending'.tr(context)
                        : 'wcj_done'.tr(context),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teal600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('cancel'.tr(context),
                    style: const TextStyle(
                        color: AppColors.slate500, fontSize: 15)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
