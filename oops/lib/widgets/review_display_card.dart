// File: lib/widgets/review_display_card.dart

import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app/theme/app_colors.dart';
import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../l10n/app_translations.dart';

class ReviewDisplayCard extends StatelessWidget {
  final ReviewModel review;
  final String titleText;

  const ReviewDisplayCard({
    super.key,
    required this.review,
    this.titleText = 'Customer Rating & Review',
  });

  Widget _buildStarRow(double rating, {double size = 18}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starVal = index + 1;
        IconData icon;
        Color color;
        if (rating >= starVal) {
          icon = Icons.star_rounded;
          color = AppColors.amber700;
        } else if (rating >= starVal - 0.5) {
          icon = Icons.star_half_rounded;
          color = AppColors.amber700;
        } else {
          icon = Icons.star_outline_rounded;
          color = AppColors.amber200;
        }
        return Icon(icon, color: color, size: size);
      }),
    );
  }

  Widget _buildMetricChip(String label, double val) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.amber50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.amber200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: TextStyle(fontSize: 11, color: AppColors.amber900, fontWeight: FontWeight.w600),
          ),
          Text(
            val.toStringAsFixed(1),
            style: TextStyle(fontSize: 11, color: AppColors.amber800, fontWeight: FontWeight.w700),
          ),
          SizedBox(width: 2),
          Icon(Icons.star_rounded, size: 12, color: AppColors.warning),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.amber300, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.warning.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.warningSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(LucideIcons.sparkles, color: AppColors.amber800, size: 22),
                  ),
                  SizedBox(width: 12),
                  Text(
                    titleText,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.slate900,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.amber50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.amber300),
                ),
                child: Row(
                  children: [
                    Text(
                      review.overallRating.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.amber900,
                      ),
                    ),
                    SizedBox(width: 3),
                    Icon(Icons.star_rounded, size: 16, color: AppColors.amber700),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14),

          // Overall Stars
          Row(
            children: [
              _buildStarRow(review.overallRating, size: 22),
              SizedBox(width: 10),
              if (review.wouldRecommend)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.emerald50,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.emerald200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.thumb_up_rounded, size: 12, color: AppColors.successDark),
                      SizedBox(width: 4),
                      Text('recommended'.tr(context),
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.emerald700),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: 14),

          // Rating Breakdown Chips
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _buildMetricChip('Punctuality', review.punctualityRating),
              _buildMetricChip('Quality', review.qualityRating),
              _buildMetricChip('Professionalism', review.professionalismRating),
              _buildMetricChip('Communication', review.communicationRating),
            ],
          ),

          // Review Title & Comment
          if (review.reviewTitle != null && review.reviewTitle!.isNotEmpty) ...[
            SizedBox(height: 14),
            Text(
              review.reviewTitle!,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.slate900,
              ),
            ),
          ],

          if (review.reviewComment != null && review.reviewComment!.isNotEmpty) ...[
            SizedBox(height: 6),
            Text(
              '"${review.reviewComment!}"',
              style: TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: AppColors.slate700,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
