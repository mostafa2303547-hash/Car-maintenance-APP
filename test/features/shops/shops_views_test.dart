import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/shop.dart';
import 'package:car_maintenance/features/shops/views/shops_list_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

/// The Shops tab alone, as the Services tab shows it.
const _shopsRoute = '/test/shops';
final _routes = <String, WidgetBuilder>{
  _shopsRoute: (_) => const Scaffold(body: ShopsListView()),
};

/// Taps a widget after scrolling it into view (the test phone is small).
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets('empty Shops tab in $language', (tester) async {
      await pumpApp(
        tester,
        initialRoute: _shopsRoute,
        extraRoutes: _routes,
        language: language,
      );
      expect(
        find.text(language == 'en' ? 'No shops yet' : 'لا توجد ورش بعد'),
        findsOneWidget,
      );
      expect(
        find.text(language == 'en' ? 'Add shop' : 'إضافة ورشة'),
        findsOneWidget,
      );
      final direction = Directionality.of(
        tester.element(find.byType(ShopsScreen)),
      );
      expect(
        direction,
        language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('shop cards render in $language without overflow', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        initialRoute: _shopsRoute,
        extraRoutes: _routes,
        language: language,
      );
      app.repositories.shops.addShop(
        const Shop(
          id: '',
          name: 'A workshop with a really long name in Nasr City',
          mapsUrl: 'https://maps.app.goo.gl/abc',
          worksOn: [
            BuiltInCategories.brakes,
            BuiltInCategories.tyres,
            'Gearbox',
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('really long name'), findsOneWidget);
      expect(find.byIcon(Icons.map_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('add a shop: errors first, then it is saved and listed', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      initialRoute: _shopsRoute,
      extraRoutes: _routes,
    );
    await _tap(tester, find.text('Add shop'));

    // Empty name and a broken link.
    await tester.enterText(
      find.widgetWithText(TextField, 'Google Maps link (optional)'),
      'abc',
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Save shop'));
    expect(find.text("Enter the shop's name."), findsOneWidget);
    expect(
      find.text('Enter a full link that starts with https://'),
      findsOneWidget,
    );
    expect(app.repositories.shops.shops, isEmpty);

    await tester.enterText(
      find.widgetWithText(TextField, 'Shop name'),
      'Fast Fix',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Google Maps link (optional)'),
      'https://maps.app.goo.gl/abc',
    );
    await _tap(tester, find.text('Braking System'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Save shop'));

    final saved = app.repositories.shops.shops.single;
    expect(saved.name, 'Fast Fix');
    expect(saved.worksOn, [BuiltInCategories.brakes]);
    // Back on the list.
    expect(find.text('Fast Fix'), findsOneWidget);
    expect(find.text('Braking System'), findsOneWidget);
  });

  testWidgets('tap a shop to edit it, then delete it after confirming', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      initialRoute: _shopsRoute,
      extraRoutes: _routes,
    );
    app.repositories.shops.addShop(const Shop(id: '', name: 'Fast Fix'));
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Fast Fix'));
    expect(find.text('Edit shop'), findsWidgets);

    await _tap(tester, find.text('Delete shop'));
    // Cancel keeps it.
    await _tap(tester, find.text('Cancel'));
    expect(app.repositories.shops.shops, hasLength(1));

    await _tap(tester, find.text('Delete shop'));
    await _tap(tester, find.text('Delete'));
    expect(app.repositories.shops.shops, isEmpty);
    expect(find.text('No shops yet'), findsOneWidget);
  });
}
