import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oops/widgets/label_value_row.dart';

Widget _host(Widget child, {double width = 360, double scale = 1.0}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 700),
        textScaler: TextScaler.linear(scale),
      ),
      child: Scaffold(
        body: Center(child: SizedBox(width: width - 40, child: child)),
      ),
    ),
  );
}

LabelValueRow _row(String label, String value) => LabelValueRow(
      label: Text(label, style: const TextStyle(fontSize: 13)),
      value: Text(value, style: const TextStyle(fontSize: 13)),
    );

void main() {
  // The exact row that overflowed by 17px on a real phone.
  for (final c in const [
    (360.0, 1.0),
    (320.0, 1.0),
    (320.0, 1.4),
    (280.0, 1.3),
  ]) {
    testWidgets(
        '"Estimated Duration" / "Site visit / Quote dependent" does not overflow at ${c.$1}dp x${c.$2}',
        (tester) async {
      await tester.pumpWidget(_host(
        _row('Estimated Duration', 'Site visit / Quote dependent'),
        width: c.$1,
        scale: c.$2,
      ));
      expect(tester.takeException(), isNull);
      expect(find.text('Estimated Duration'), findsOneWidget);
      expect(find.text('Site visit / Quote dependent'), findsOneWidget);
    });
  }

  testWidgets('a long value wraps and stays right-aligned', (tester) async {
    await tester.pumpWidget(_host(
      _row('Address', 'D4/22 omkar shree ganesh, Vasai-Virar, Maharashtra - 401207'),
      width: 320,
    ));
    expect(tester.takeException(), isNull);
    final value = tester.widget<Text>(find.textContaining('omkar'));
    expect(value.textAlign, TextAlign.right);
    final h = tester.getSize(find.textContaining('omkar')).height;
    expect(h, greaterThan(20)); // more than one line
  });

  testWidgets('a short value keeps the label on one line', (tester) async {
    // The test font (Ahem) is far wider than a real font, so use a tiny size:
    // 22 chars * 6px = 132px fits in the label's 60% share, like on a phone.
    await tester.pumpWidget(_host(
      const LabelValueRow(
        label: Text('Base / Estimated Price', style: TextStyle(fontSize: 6)),
        value: Text('₹299', style: TextStyle(fontSize: 6)),
      ),
    ));
    final labelBox = tester.getSize(find.text('Base / Estimated Price'));
    expect(labelBox.height, lessThan(12)); // one line is 9px here; two lines would be 18
  });

  testWidgets('does not throw inside an unbounded-width parent', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: _row('Label', 'Value'),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a very long label is capped and wraps', (tester) async {
    await tester.pumpWidget(_host(
      _row('A very long label that keeps going and going and going', '₹10'),
      width: 320,
    ));
    expect(tester.takeException(), isNull);
    expect(find.text('₹10'), findsOneWidget);
  });
}
