// File:
// lib/customer/favorites/favorite_professionals_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../app/routes/app_routes.dart';
import '../../l10n/app_translations.dart';

class FavoriteProfessionalsScreen extends StatefulWidget {
  const FavoriteProfessionalsScreen({super.key});

  @override
  State<FavoriteProfessionalsScreen> createState() => _FavoriteProfessionalsScreenState();
}

class _FavoriteProfessionalsScreenState extends State<FavoriteProfessionalsScreen> {
  final List<Map<String, dynamic>> _favorites = [
    {
      'id': '1',
      'name': 'Sunil Verma',
      'profession': 'Master Electrician',
      'rating': '4.95',
      'jobs': '142 Jobs',
      'experience': '8 Yrs Exp',
      'distance': '1.8 km away',
      'available': 'Available Today',
    },
    {
      'id': '2',
      'name': 'Ramesh Kumar',
      'profession': 'Senior AC Technician',
      'rating': '4.88',
      'jobs': '98 Jobs',
      'experience': '6 Yrs Exp',
      'distance': '2.4 km away',
      'available': 'Available Tomorrow',
    },
    {
      'id': '3',
      'name': 'Suresh Patel',
      'profession': 'Plumbing Specialist',
      'rating': '4.92',
      'jobs': '210 Jobs',
      'experience': '10 Yrs Exp',
      'distance': '3.1 km away',
      'available': 'Available Today',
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
        title: Text('favorite_professionals'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // ── Search Input ─────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: const Row(
                  children: [
                    Icon(LucideIcons.search, color: AppColors.slate500),
                    SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search saved technicians...',
                          hintStyle: TextStyle(fontSize: 13, color: AppColors.slate400),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          errorBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          filled: false,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Favorite Cards List ──────────────────────────────────
              _favorites.isEmpty
                  ? _buildEmptyState()
                  : Column(
                      children: List.generate(_favorites.length, (index) {
                        final fav = _favorites[index];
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
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: const BoxDecoration(color: AppColors.primaryTint, shape: BoxShape.circle),
                                    child: const Icon(LucideIcons.hardHat, color: AppColors.primary, size: 28),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(fav['name'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                                            IconButton(
                                              icon: const Icon(Icons.favorite_rounded, color: AppColors.error, size: 20),
                                              onPressed: () {
                                                setState(() => _favorites.removeAt(index));
                                              },
                                            ),
                                          ],
                                        ),
                                        Text('${fav['profession']} • ${fav['experience']}', style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: AppColors.starRating, size: 16),
                                  const SizedBox(width: 4),
                                  Text(fav['rating'] as String, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                                  const SizedBox(width: 4),
                                  Text('(${fav['jobs']})', style: const TextStyle(fontSize: 11, color: AppColors.slate400)),
                                  const Spacer(),
                                  Text(fav['distance'] as String, style: const TextStyle(fontSize: 11, color: AppColors.slate500)),
                                ],
                              ),

                              const SizedBox(height: 14),
                              const Divider(color: AppColors.slate100, height: 1),
                              const SizedBox(height: 12),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: AppColors.green100, borderRadius: BorderRadius.circular(8)),
                                    child: Text(fav['available'] as String, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.green600)),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pushNamed(context, AppRoutes.customerServices),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    child: Text('book_again'.tr(context), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                    ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(color: AppColors.red50, shape: BoxShape.circle),
              child: const Icon(Icons.favorite_border_rounded, color: AppColors.error, size: 40),
            ),
            const SizedBox(height: 16),
            Text('no_favorite_professionals_yet'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
            const SizedBox(height: 6),
            Text('start_adding_your_trusted_professionals'.tr(context), textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: AppColors.slate500)),
          ],
        ),
      ),
    );
  }
}
