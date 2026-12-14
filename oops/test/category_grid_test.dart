import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oops/models/category_model.dart';
import 'package:oops/widgets/category_grid.dart';

const _names = [
  'General Home Services',
  'Electrical',
  'Plumbing',
  'Cleaning',
  'Painting',
  'Carpentry',
  'AC Repair',
  'Appliance Repair',
  'Pest Control',
  'Water Purifier Service',
];

List<CategoryModel> _cats(int n) => List.generate(
      n,
      (i) => CategoryModel(
        id: 'c$i',
        name: _names[i % _names.length],
        slug: _names[i % _names.length].toLowerCase().replaceAll(' ', '-'),
      ),
    );

Future<void> _pump(
  WidgetTester t,
  Widget grid, {
  double width = 360,
  double textScale = 1,
  String locale = 'en',
}) async {
  t.view.physicalSize = Size(width, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    locale: Locale(locale),
    supportedLocales: const [Locale('en'), Locale('hi'), Locale('mr')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: MediaQuery(
      data: MediaQueryData(size: Size(width, 800), textScaler: TextScaler.linear(textScale)),
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: grid,
        ),
      ),
    ),
  ));
}

void main() {
  testWidgets('more categories than fit: 7 tiles + "View all +N"', (t) async {
    await _pump(
      t,
      CategoryGrid(
        categories: _cats(8),
        totalCount: 10,
        maxItems: 8,
        onTap: (_) {},
        onViewAll: () {},
      ),
    );
    expect(find.byType(CategoryTile), findsNWidgets(7));
    expect(find.byType(ViewAllCategoryTile), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('total unknown and first page full: View all without a number', (t) async {
    await _pump(
      t,
      CategoryGrid(categories: _cats(8), maxItems: 8, onTap: (_) {}, onViewAll: () {}),
    );
    expect(find.byType(CategoryTile), findsNWidgets(7));
    expect(find.byType(ViewAllCategoryTile), findsOneWidget);
    expect(find.textContaining('+'), findsNothing);
  });

  testWidgets('everything fits: no View all tile', (t) async {
    await _pump(
      t,
      CategoryGrid(
        categories: _cats(5),
        totalCount: 5,
        maxItems: 8,
        onTap: (_) {},
        onViewAll: () {},
      ),
    );
    expect(find.byType(CategoryTile), findsNWidgets(5));
    expect(find.byType(ViewAllCategoryTile), findsNothing);
  });

  testWidgets('rows are only as tall as their labels', (t) async {
    // Row 1 has a 3-line name, row 2 only one-line names.
    final cats = [
      const CategoryModel(id: 'a', name: 'General Home Services'),
      const CategoryModel(id: 'b', name: 'Electrical'),
      const CategoryModel(id: 'c', name: 'Plumbing'),
      const CategoryModel(id: 'd', name: 'Cleaning'),
      const CategoryModel(id: 'e', name: 'Painting'),
      const CategoryModel(id: 'f', name: 'Carpentry'),
      const CategoryModel(id: 'g', name: 'AC'),
      const CategoryModel(id: 'h', name: 'Pest'),
    ];
    await _pump(t, CategoryGrid(categories: cats, onTap: (_) {}), width: 320);
    final rows = find.descendant(of: find.byType(CategoryGrid), matching: find.byType(Row));
    final h1 = t.getSize(rows.at(0)).height;
    final h2 = t.getSize(rows.at(1)).height;
    expect(h2, lessThan(h1));
    expect(t.takeException(), isNull);
  });

  for (final locale in ['en', 'hi', 'mr']) {
    testWidgets('no overflow at 320 dp, large text, $locale', (t) async {
      await _pump(
        t,
        CategoryGrid(
          categories: _cats(10),
          totalCount: 10,
          maxItems: 8,
          onTap: (_) {},
          onViewAll: () {},
        ),
        width: 320,
        textScale: 1.3,
        locale: locale,
      );
      expect(t.takeException(), isNull);
      await _pump(
        t,
        CategoryGrid(categories: _cats(10), columns: 3, onTap: (_) {}),
        width: 320,
        textScale: 1.3,
        locale: locale,
      );
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('tiles are tappable and named for screen readers', (t) async {
    CategoryModel? tapped;
    var viewAll = 0;
    await _pump(
      t,
      CategoryGrid(
        categories: _cats(8),
        totalCount: 10,
        maxItems: 8,
        onTap: (c) => tapped = c,
        onViewAll: () => viewAll++,
      ),
    );
    await t.tap(find.text('Electrical'));
    expect(tapped?.id, 'c1');
    await t.tap(find.byType(ViewAllCategoryTile));
    expect(viewAll, 1);
    expect(find.bySemanticsLabel('Electrical'), findsOneWidget);
  });
}
