// File:
// lib/customer/normal_booking/booking_status/booking_status_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';

class BookingStatusScreen extends StatelessWidget {
  BookingStatusScreen({super.key});

  final List<Map<String, dynamic>> _timelineSteps = [
    {
      'title': 'Booking Confirmed',
      'time': '10:15 AM',
      'desc': 'Service request received & accepted.',
      'status': 'completed',
    },
    {
      'title': 'Professional Assigned',
      'time': '10:16 AM',
      'desc': 'Ramesh Kumar accepted the task.',
      'status': 'completed',
    },
    {
      'title': 'Worker On The Way',
      'time': '10:20 AM',
      'desc': 'Technician is en route (1.8 km away).',
      'status': 'completed',
    },
    {
      'title': 'Work In Progress',
      'time': '10:35 AM',
      'desc': 'OTP verified & electrical repair started.',
      'status': 'active',
    },
    {
      'title': 'Work Completed & Review',
      'time': 'Pending',
      'desc': 'Inspection & final bill generation.',
      'status': 'pending',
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
        title: Text('live_booking_status'.tr(context),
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
              // ── Active Status Highlight Card ─────────────────────────
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: AppColors.black10, blurRadius: 16, offset: const Offset(0, 8)),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                      child: Icon(LucideIcons.hardHat, color: Colors.white, size: 32),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('current_status'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryTint)),
                          SizedBox(height: 2),
                          Text('work_in_progress'.tr(context), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                          SizedBox(height: 2),
                          Text('ramesh_is_currently_replacing_switchboard'.tr(context), style: TextStyle(fontSize: 12, color: AppColors.sky100)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 28),

              // ── Timeline Header ──────────────────────────────────────
              Text('service_progress_timeline'.tr(context),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
              ),
              SizedBox(height: 16),

              // ── Vertical Timeline ────────────────────────────────────
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  children: List.generate(_timelineSteps.length, (index) {
                    final step = _timelineSteps[index];
                    final isLast = index == _timelineSteps.length - 1;
                    final isCompleted = step['status'] == 'completed';
                    final isActive = step['status'] == 'active';

                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Timeline Dot & Line Column
                          Column(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: isCompleted
                                      ? AppColors.green600
                                      : (isActive ? AppColors.primary : AppColors.slate200),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: isCompleted
                                      ? Icon(LucideIcons.check, color: Colors.white, size: 16)
                                      : (isActive
                                          ? Container(width: 10, height: 10, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle))
                                          : null),
                                ),
                              ),
                              if (!isLast)
                                Expanded(
                                  child: Container(
                                    width: 2,
                                    margin: EdgeInsets.symmetric(vertical: 4),
                                    color: isCompleted ? AppColors.green600 : AppColors.slate200,
                                  ),
                                ),
                            ],
                          ),

                          SizedBox(width: 16),

                          // Content Column
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(bottom: 20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        step['title'] as String,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: isActive || isCompleted ? FontWeight.w800 : FontWeight.w600,
                                          color: isActive || isCompleted ? AppColors.slate900 : AppColors.slate400,
                                        ),
                                      ),
                                      Text(
                                        step['time'] as String,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isActive ? AppColors.primary : AppColors.slate400,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    step['desc'] as String,
                                    style: TextStyle(fontSize: 13, color: AppColors.slate500, height: 1.4),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),

              SizedBox(height: 24),

              // ── Support & Emergency Button Row ────────────────────────
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.help_outline_rounded, size: 18),
                      label: Text('get_support'.tr(context)),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: AppColors.primary),
                        foregroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.sos_rounded, size: 18),
                      label: Text('emergency_sos'.tr(context)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: 14),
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
