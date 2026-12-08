import 'package:flutter/widgets.dart';

import '../../l10n/app_translations.dart';

/// "₹0 – ₹0" (or a missing price) is a data gap, not a price. Show a plain
/// "Price on request" instead of a number that looks like the service is free.
class PriceText {
  PriceText._();

  /// True when [raw] has no digit other than zero ("₹0 – ₹0", "₹0", "").
  static bool isZeroPrice(String raw) {
    final nums = RegExp(r'\d[\d,]*')
        .allMatches(raw)
        .map((m) => int.tryParse(m.group(0)!.replaceAll(',', '')) ?? 0);
    return nums.isEmpty || nums.every((n) => n == 0);
  }

  static String clean(BuildContext context, String raw) =>
      isZeroPrice(raw) ? 'price_on_request'.tr(context) : raw;
}
