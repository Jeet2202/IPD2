import 'package:flutter/material.dart';

import '../../widgets/app_shimmer.dart';

/// Card-shaped placeholder rows shown while a list loads, so the screen never
/// goes blank. Purely visual; it holds no data.
class ListSkeleton extends StatelessWidget {
  final int count;
  const ListSkeleton({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            AppShimmer(width: 64, height: 64, borderRadius: 12),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppShimmer(width: 160, height: 14),
                  SizedBox(height: 10),
                  AppShimmer(width: 110, height: 12),
                  SizedBox(height: 10),
                  AppShimmer(width: 70, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
