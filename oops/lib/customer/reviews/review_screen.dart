// File:
// lib/customer/reviews/review_screen.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_translations.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int _selectedRating = 5;
  bool _wouldRecommend = true;
  final TextEditingController _commentController = TextEditingController();

  final List<String> _feedbackChips = [
    'Professional',
    'On Time',
    'Clean Work',
    'Highly Skilled',
    'Affordable',
    'Friendly Behavior',
  ];

  final Set<String> _selectedChips = {'Professional', 'On Time', 'Clean Work'};

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.slate900),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('rate_review'.tr(context),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.slate900),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── Worker Header Card ──────────────────────────────────
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(color: AppColors.primaryTint, shape: BoxShape.circle),
                      child: Icon(LucideIcons.user, size: 36, color: AppColors.primary),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ramesh_kumar'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                          SizedBox(height: 2),
                          Text('senior_electrician_switchboard_repair'.tr(context), style: TextStyle(fontSize: 12, color: AppColors.slate500)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 28),

              // ── Interactive Star Rating Bar ──────────────────────────
              Text('how_was_your_overall_experience'.tr(context),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.slate900),
              ),
              SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starValue = index + 1;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedRating = starValue),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6.0),
                      child: Icon(
                        Icons.star_rounded,
                        size: 42,
                        color: starValue <= _selectedRating ? AppColors.starRating : AppColors.slate200,
                      ),
                    ),
                  );
                }),
              ),

              SizedBox(height: 8),
              Text(
                _getRatingLabel(_selectedRating),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary),
              ),

              SizedBox(height: 28),

              // ── Quick Feedback Chips ──────────────────────────────────
              Align(
                alignment: Alignment.centerLeft,
                child: Text('what_did_you_like_the'.tr(context),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900),
                ),
              ),
              SizedBox(height: 12),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _feedbackChips.map((chip) {
                  final isSelected = _selectedChips.contains(chip);
                  return FilterChip(
                    label: Text(chip),
                    selected: isSelected,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? Colors.white : AppColors.slate700,
                    ),                    selectedColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: isSelected ? AppColors.primary : AppColors.slate300),
                    ),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedChips.add(chip);
                        } else {
                          _selectedChips.remove(chip);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              SizedBox(height: 28),

              // ── Review Text Field ────────────────────────────────────
              Align(
                alignment: Alignment.centerLeft,
                child: Text('write_your_detailed_review'.tr(context),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.slate900),
                ),
              ),
              SizedBox(height: 8),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate300),
                ),
                child: TextField(
                  controller: _commentController,
                  maxLines: 4,
                  style: TextStyle(fontSize: 14, color: AppColors.slate900),
                  decoration: const InputDecoration(
                    hintText: 'Share feedback about Ramesh\'s work quality, behavior...',
                    hintStyle: TextStyle(fontSize: 13, color: AppColors.slate400),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.all(14),
                  ),
                ),
              ),

              SizedBox(height: 24),

              // ── Would Recommend Toggle ───────────────────────────────
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('would_you_recommend_ally'.tr(context), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.slate900)),
                    Row(
                      children: [
                        ChoiceChip(
                          label: Text('yes'.tr(context)),
                          selected: _wouldRecommend,
                          selectedColor: AppColors.green100,
                          labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _wouldRecommend ? AppColors.green600 : AppColors.slate500),
                          onSelected: (_) => setState(() => _wouldRecommend = true),
                        ),
                        SizedBox(width: 8),
                        ChoiceChip(
                          label: Text('no'.tr(context)),
                          selected: !_wouldRecommend,
                          selectedColor: AppColors.red50,
                          labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: !_wouldRecommend ? AppColors.error : AppColors.slate500),
                          onSelected: (_) => setState(() => _wouldRecommend = false),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              SizedBox(height: 32),

              // ── Action Buttons ────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text('submit_review'.tr(context), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),

              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  String _getRatingLabel(int rating) {
    switch (rating) {
      case 5:
        return 'Excellent! 🌟🌟🌟🌟🌟';
      case 4:
        return 'Very Good! 👍';
      case 3:
        return 'Average 😐';
      case 2:
        return 'Poor 👎';
      default:
        return 'Very Bad 😡';
    }
  }
}
