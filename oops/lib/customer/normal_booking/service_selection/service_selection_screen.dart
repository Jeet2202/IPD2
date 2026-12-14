// File:
// lib/customer/normal_booking/service_selection/service_selection_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../app/routes/app_routes.dart';
import '../../../l10n/app_translations.dart';

class ServiceSelectionScreen extends StatefulWidget {
  const ServiceSelectionScreen({super.key});

  @override
  State<ServiceSelectionScreen> createState() => _ServiceSelectionScreenState();
}

class _ServiceSelectionScreenState extends State<ServiceSelectionScreen> {
  final TextEditingController _problemDescriptionController = TextEditingController();
  final Set<String> _selectedTasks = {'Wiring Repair'};

  final List<String> _commonTasks = [
    'Wiring Repair',
    'Switch & Socket Installation',
    'Short Circuit Fix',
    'MCB Tripping Issue',
    'Ceiling Fan Fitting',
    'Heavy Appliance Line',
    'Inverter Setup',
    'Chandelier Hanging',
  ];

  final List<String> _dummyImages = [
    'Image 1',
    'Image 2',
  ];

  @override
  void dispose() {
    _problemDescriptionController.dispose();
    super.dispose();
  }

  void _toggleTask(String task) {
    setState(() {
      if (_selectedTasks.contains(task)) {
        _selectedTasks.remove(task);
      } else {
        _selectedTasks.add(task);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text('step_1_of_3'.tr(context),
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
            Text('service_selection'.tr(context),
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.slate900),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Selected Service Summary Card ─────────────────────
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primaryBorder, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(LucideIcons.zap, color: Colors.white, size: 30),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('electrical_repair_installation'.tr(context),
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900),
                            ),
                            SizedBox(height: 3),
                            Text('est_price_149_499_3060'.tr(context),
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 28),

                // ── Question Header ───────────────────────────────────
                Text('what_work_do_you_need'.tr(context),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.slate900,
                    letterSpacing: -0.4,
                  ),
                ),
                SizedBox(height: 6),
                Text('select_one_or_multiple_tasks'.tr(context),
                  style: TextStyle(fontSize: 13, color: AppColors.slate500),
                ),

                SizedBox(height: 16),

                // ── Multi-select Task Chips ───────────────────────────
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _commonTasks.map((task) {
                    final isSelected = _selectedTasks.contains(task);
                    return FilterChip(
                      label: Text(task),
                      selected: isSelected,
                      showCheckmark: true,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                        color: isSelected ? Colors.white : AppColors.slate700,
                      ),
                      backgroundColor: AppColors.slate50,
                      selectedColor: AppColors.primary,
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected ? AppColors.primary : AppColors.slate200,
                          width: 1.5,
                        ),
                      ),
                      onSelected: (_) => _toggleTask(task),
                    );
                  }).toList(),
                ),

                SizedBox(height: 28),

                // ── Problem Description Field ──────────────────────────
                Text('describe_your_problem_optional'.tr(context),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900),
                ),
                SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.slate50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.slate200, width: 1.5),
                  ),
                  child: TextField(
                    controller: _problemDescriptionController,
                    maxLines: 4,
                    style: TextStyle(fontSize: 14, color: AppColors.slate900),
                    decoration: const InputDecoration(
                      hintText: 'e.g. Living room switchboard sparking when turning on AC...',
                      hintStyle: TextStyle(fontSize: 13, color: AppColors.slate400),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.all(16),
                    ),
                  ),
                ),

                SizedBox(height: 28),

                // ── Upload Photos Section ─────────────────────────────
                Text('upload_photos_of_the_issue'.tr(context),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900),
                ),
                SizedBox(height: 6),
                Text('helps_the_professional_bring_proper'.tr(context),
                  style: TextStyle(fontSize: 12, color: AppColors.slate500),
                ),
                SizedBox(height: 14),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Add Photo Button
                      GestureDetector(
                        onTap: () {
                          // Photo upload picker placeholder
                        },
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: AppColors.slate100,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.slate300, style: BorderStyle.solid, width: 1.5),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(LucideIcons.camera, color: AppColors.textPrimary, size: 26),
                              SizedBox(height: 4),
                              Text('add_photo'.tr(context), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(width: 12),

                      // Uploaded Image Previews
                      ..._dummyImages.map((img) {
                        return Container(
                          width: 84,
                          height: 84,
                          margin: EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            color: AppColors.sky100,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.accentSky),
                          ),
                          child: Stack(
                            children: [
                              Center(
                                child: Icon(LucideIcons.image, color: AppColors.accentSky, size: 36),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() => _dummyImages.remove(img));
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: AppColors.error,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(LucideIcons.x, size: 14, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                SizedBox(height: 100), // Bottom spacing for fixed button
              ],
            ),
          ),

          // ── Bottom Fixed Continue Button ─────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.bookingSchedule),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text('continue_to_date_time'.tr(context),
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.2),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(LucideIcons.arrowRight, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
