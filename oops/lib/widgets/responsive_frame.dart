import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';

/// App-wide responsive shell (wired in `MaterialApp.builder`).
///
///  * Phones: untouched layout, but system text scaling is clamped to
///    0.9–1.25× so large accessibility fonts cannot break cards/rows.
///  * Tablets / foldables / desktop / web: content is kept to a readable
///    column (max [maxWidth]) centred on a neutral backdrop instead of
///    stretching phone layouts edge to edge.
class ResponsiveFrame extends StatelessWidget {
  final Widget child;

  const ResponsiveFrame({super.key, required this.child});

  static const double maxWidth = 560;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final scaler = mq.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.25);

    if (mq.size.width <= maxWidth + 32) {
      return MediaQuery(data: mq.copyWith(textScaler: scaler), child: child);
    }

    return ColoredBox(
      color: AppColors.slate100,
      child: Center(
        child: SizedBox(
          width: maxWidth,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              border: Border.symmetric(
                vertical: BorderSide(color: AppColors.divider),
              ),
            ),
            child: MediaQuery(
              data: mq.copyWith(
                size: Size(maxWidth, mq.size.height),
                textScaler: scaler,
              ),
              child: ClipRect(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
