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

  /// "₹100 – ₹100" is one price, not a range: collapse it to "₹100".
  static String collapseRange(String raw) {
    final m = RegExp(
      r'^\s*(₹\s?[\d,]+)\s*[–—-]\s*(₹\s?[\d,]+)\s*$',
    ).firstMatch(raw);
    if (m == null) return raw;
    final a = m.group(1)!.replaceAll(' ', '');
    final b = m.group(2)!.replaceAll(' ', '');
    return a == b ? a : raw;
  }

  static String clean(BuildContext context, String raw) =>
      isZeroPrice(raw) ? 'price_on_request'.tr(context) : collapseRange(raw);
}
