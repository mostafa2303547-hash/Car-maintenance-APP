import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/repair.dart';
import 'package:car_maintenance/core/models/shop.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/features/repairs/views/repairs_list_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

/// The Repairs tab alone, as the Services tab shows it.
const _repairsRoute = '/test/repairs';
final _routes = <String, WidgetBuilder>{
  _repairsRoute: (_) => const Scaffold(body: RepairsListView()),
};

Repair _repair(
  String title,
  String category,
  double cost,
  DateTime date, {
  String? shopId,
}) => Repair(
  id: '',
  title: title,
  category: category,
  shopId: shopId,
  date: date,
  odometer: 51000,
  costEgp: cost,
);

/// Pumps the Repairs tab with car c1 and, if [withRepairs], 3 repairs.
Future<TestApp> _pump(
  WidgetTester tester, {
  String language = 'en',
  bool withRepairs = true,
}) async {
  final app = await pumpApp(
    tester,
    initialRoute: _repairsRoute,
    extraRoutes: _routes,
    language: language,
    theme: language == 'ar' ? AppTheme.light : null,
    cars: [testCar('c1', name: 'Corolla')],
  );
  if (withRepairs) {
    final repairs = app.repositories.repairs;
    app.repositories.shops.addShop(const Shop(id: '', name: 'Fast Fix'));
    final now = DateTime.now();
    repairs.addRepair(
      'c1',
      _repair(
        'Brake pads',
        BuiltInCategories.brakes,
        1500,
        now,
        shopId: 'shop-0',
      ),
    );
    repairs.addRepair(
      'c1',
      _repair('Oil change', BuiltInCategories.oilFilter, 800, now),
    );
    repairs.addRepair(
      'c1',
      _repair(
        'Tyres',
        BuiltInCategories.tyres,
        6000,
        DateTime(now.year - 1, 6, 1),
      ),
    );
    await tester.pumpAndSettle();
  }
  return app;
}

/// Taps a widget after scrolling it into view (the test phone is small).
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('with no car, the Repairs tab asks for one', (tester) async {
    await pumpApp(tester, initialRoute: _repairsRoute, extraRoutes: _routes);
    expect(find.text('Add your first car'), findsOneWidget);
  });

  for (final language in ['en', 'ar']) {
    testWidgets('empty Repairs tab in $language', (tester) async {
      await _pump(tester, language: language, withRepairs: false);
      expect(
        find.text(language == 'en' ? 'No repairs yet' : 'لا توجد إصلاحات بعد'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('repairs, totals and insights render in $language', (
      tester,
    ) async {
      await _pump(tester, language: language);
      final en = language == 'en';
      expect(
        find.text(en ? 'Total repair cost' : 'إجمالي تكلفة الإصلاحات'),
        findsOneWidget,
      );
      expect(find.text('Brake pads'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(RepairsScreen))),
        en ? TextDirection.ltr : TextDirection.rtl,
      );

      // Expand the insights: the three charts show.
      await _tap(tester, find.text(en ? 'Spending insights' : 'تحليل الإنفاق'));
      expect(find.text(en ? 'By month' : 'حسب الشهر'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('search and a category chip filter the list', (tester) async {
    await _pump(tester);

    await tester.enterText(
      find.widgetWithText(TextField, 'Search by title or shop'),
      'fast',
    );
    await tester.pumpAndSettle();
    expect(find.text('Brake pads'), findsOneWidget);
    expect(find.text('Oil change'), findsNothing);

    await _tap(tester, find.text('Clear filters'));
    expect(find.text('Oil change'), findsOneWidget);

    await _tap(tester, find.text('Tyres (1)'));
    expect(find.text('Brake pads'), findsNothing);
    expect(find.text('Tyres'), findsOneWidget);
  });

  testWidgets('add a repair: errors first, then saved with today\'s date', (
    tester,
  ) async {
    final app = await _pump(tester, withRepairs: false);
    await _tap(tester, find.text('Add repair'));

    await _tap(tester, find.widgetWithText(FilledButton, 'Save repair'));
    expect(find.text('Write what was done.'), findsOneWidget);
    expect(find.text('Choose a category.'), findsOneWidget);
    expect(app.repositories.repairs.repairs['c1'] ?? [], isEmpty);

    await tester.enterText(
      find.widgetWithText(TextField, 'What was done'),
      'Brake pads',
    );
    await _tap(tester, find.text('Category'));
    await _tap(tester, find.text('Braking System').last);
    await tester.enterText(find.widgetWithText(TextField, 'Odometer'), '51000');
    await tester.enterText(find.widgetWithText(TextField, 'Cost'), '1250.50');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save repair'));

    final saved = app.repositories.repairs.repairs['c1']!.single;
    final now = DateTime.now();
    expect(saved.title, 'Brake pads');
    expect(saved.shopId, isNull);
    expect(saved.costEgp, 1250.5);
    expect(saved.date, DateTime(now.year, now.month, now.day));
    expect(find.text('Brake pads'), findsOneWidget);
  });
}
