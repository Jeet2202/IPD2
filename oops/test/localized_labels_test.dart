import 'package:flutter_test/flutter_test.dart';
import 'package:oops/utils/extensions.dart';
import 'package:oops/utils/localized_labels.dart';

void main() {
  // Regression: QA found "New" / "5 yrs" / weekday names / dates stayed English
  // for Hindi and Marathi workers.
  test('rating placeholder and years follow the language', () {
    expect(LocalizedLabels.newRating('en'), 'None yet');
    expect(LocalizedLabels.newRating('hi'), 'अभी नहीं');
    expect(LocalizedLabels.years('5', 'en'), '5 yrs');
    expect(LocalizedLabels.years('5', 'hi'), '5 वर्ष');
    expect(LocalizedLabels.years('5', 'mr'), '5 वर्षे');
  });

  test('weekday labels cover all 7 days in each language', () {
    for (final lang in ['en', 'hi', 'mr']) {
      final names = [for (var d = 1; d <= 7; d++) LocalizedLabels.weekdayShort(d, lang)];
      expect(names.toSet().length, 7, reason: lang);
    }
    expect(LocalizedLabels.weekdayShort(1, 'en'), 'Mon');
    expect(LocalizedLabels.weekdayShort(7, 'hi'), 'रवि');
  });

  test('dates use the language month names and keep bad input', () {
    expect(formatPrettyDate('2026-08-10', 'en'), '10 Aug 2026');
    expect(formatPrettyDate('2026-08-10', 'hi'), '10 अग॰ 2026');
    expect(formatPrettyDate('2026-12-06', 'mr'), '6 डिसें 2026');
    expect(formatPrettyDate('not a date', 'hi'), 'not a date');
  });
}
