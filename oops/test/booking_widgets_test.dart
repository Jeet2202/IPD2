import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oops/shared/loaders/list_skeleton.dart';
import 'package:oops/widgets/booking_step_bar.dart';

void main() {
  testWidgets('BookingStepBar shows both steps in Hindi at 360dp', (t) async {
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(
      locale: Locale('hi'),
      supportedLocales: [Locale('hi'), Locale('en')],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: BookingStepBar(current: 2)),
    ));
    expect(find.text('बुकिंग विवरण'), findsOneWidget);
    expect(find.text('बुकिंग सारांश'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('ListSkeleton renders without overflow', (t) async {
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: ListSkeleton())));
    expect(find.byType(ListSkeleton), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
