import 'package:flutter_test/flutter_test.dart';
import 'package:oops/shared/utils/price_text.dart';

void main() {
  // Regression: a service with price 0-0 showed "₹0 – ₹0" on the home card.
  test('zero or missing prices are not prices', () {
    expect(PriceText.isZeroPrice('₹0 – ₹0'), isTrue);
    expect(PriceText.isZeroPrice('₹0'), isTrue);
    expect(PriceText.isZeroPrice(''), isTrue);
    expect(PriceText.isZeroPrice('₹0.00'), isTrue);
  });

  test('real prices and ranges are kept', () {
    expect(PriceText.isZeroPrice('₹249 – ₹399'), isFalse);
    expect(PriceText.isZeroPrice('₹1,499'), isFalse);
    expect(PriceText.isZeroPrice('₹0 – ₹500'), isFalse);
  });
}
