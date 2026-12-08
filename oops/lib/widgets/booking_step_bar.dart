import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../l10n/app_translations.dart';

/// Two-step progress bar for the booking flow (Details, then Summary).
/// Display only: it never navigates.
class BookingStepBar extends StatelessWidget {
  final int current; // 1 or 2
  const BookingStepBar({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    Widget seg(int step, String key) {
      final done = step <= current;
      return Expanded(
        child: Column(
          children: [
            Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: done ? AppColors.primary : AppColors.slate200,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              key.tr(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                color: done ? AppColors.primary : AppColors.slate400,
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 0, 17, 4),
      child: Row(children: [
        seg(1, 'booking_details'),
        seg(2, 'booking_summary'),
      ]),
    );
  }
}
