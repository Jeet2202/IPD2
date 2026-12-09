// File:
// lib/customer/bookings/booking_history/booking_history_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../../l10n/app_translations.dart';

class BookingHistoryScreen extends StatelessWidget {
  const BookingHistoryScreen({super.key});

  final List<Map<String, dynamic>> _history = const [
    {
      'id': '#HIS-98412',
      'service': 'Electrical DB Short Circuit Repair',
      'date': '30 Jul 2026',
      'tech': 'Sunil Verma',
      'amount': '₹4,850',
      'rating': 5,
    },
    {
      'id': '#HIS-84192',
      'service': 'Split AC Foam & Jet Washing',
      'date': '12 Jun 2026',
      'tech': 'Ramesh Kumar',
      'amount': '₹1,299',
      'rating': 5,
    },
    {
      'id': '#HIS-74910',
      'service': 'Kitchen Sink Pipe Replacement',
      'date': '04 May 2026',
      'tech': 'Suresh Patel',
      'amount': '₹550',
      'rating': 4,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('completed_history'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Statistics Overview Card ────────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: AppColors.black10, blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _StatCol(title: 'Completed', val: '18 Jobs'),
                    _StatCol(title: 'Total Spent', val: '₹14,250'),
                    _StatCol(title: 'Saved', val: '₹2,450'),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Search & Header ─────────────────────────────────────
              Text('past_bookings'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
              const SizedBox(height: 12),

              Column(
                children: _history.map((h) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.slate200),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(h['id'] as String, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.slate500)),
                            Row(
                              children: List.generate(
                                h['rating'] as int,
                                (index) => const Icon(Icons.star_rounded, color: AppColors.starRating, size: 16),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          h['service'] as String,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Done by ${h['tech']} • ${h['date']}',
                          style: const TextStyle(fontSize: 12, color: AppColors.slate500),
                        ),
                        const SizedBox(height: 14),
                        const Divider(color: AppColors.slate100, height: 1),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(h['amount'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                            Row(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () {},
                                  icon: const Icon(LucideIcons.download, size: 14),
                                  label: Text('invoice'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    side: const BorderSide(color: AppColors.slate300),
                                    foregroundColor: AppColors.slate900,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: Text('book_again'.tr(context), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  final String title;
  final String val;

  const _StatCol({required this.title, required this.val});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryTint)),
        const SizedBox(height: 4),
        Text(val, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
      ],
    );
  }
}
