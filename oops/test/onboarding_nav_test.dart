import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oops/customer/onboarding/onboarding_widgets.dart';

Widget _host(double width, double textScale, String label) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 700),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: width,
            child: OnboardingBottomNav(
              activePage: 2,
              totalPages: 3,
              onNext: () {},
              onBack: () {},
              nextLabel: label,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  for (final c in const [
    (360.0, 1.0, 'Get Started'),
    (320.0, 1.0, 'Get Started'),
    (320.0, 1.4, 'Get Started'),
    (320.0, 1.4, 'शुरू करें'),
    (280.0, 1.3, 'Get Started'),
  ]) {
    testWidgets('bottom nav does not overflow at ${c.$1}dp x${c.$2} "${c.$3}"',
        (tester) async {
      await tester.pumpWidget(_host(c.$1, c.$2, c.$3));
      expect(tester.takeException(), isNull);
      expect(find.text(c.$3), findsOneWidget);
      expect(find.text('Back'), findsOneWidget);
    });
  }
}
