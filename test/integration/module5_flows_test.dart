// Integration test of module 5 (Repairs & Shops) with its neighbours: the
// bottom bar and Services tab (task 1.4), the selected car (1.5) and Home's
// "Last repair" card (2.2). It runs the app's real routes, views and
// controllers over the in-memory repositories (no Firebase).
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

/// Taps a widget after scrolling it into view.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// A bottom bar item.
Finder _navItem(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  testWidgets('shop, repair at it, filters kept, shop deleted, Home', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      initialRoute: AppRoutes.main,
      cars: [testCar('c1', name: 'Corolla')],
      size: const Size(390, 844),
    );

    // 1. Services → Shops → add "Fast Fix" (works on brakes).
    await _tap(tester, _navItem('Services'));
    await _tap(tester, find.widgetWithText(Tab, 'Shops'));
    await _tap(tester, find.text('Add shop'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Shop name'),
      'Fast Fix',
    );
    await _tap(tester, find.text('Braking System'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Save shop'));
    expect(find.text('Fast Fix'), findsOneWidget);

    // 2. Repairs → add a repair done at Fast Fix.
    await _tap(tester, find.widgetWithText(Tab, 'Repairs'));
    await _tap(tester, find.text('Add repair'));
    await tester.enterText(
      find.widgetWithText(TextField, 'What was done'),
      'Brake pads',
    );
    await _tap(tester, find.text('Category'));
    await _tap(tester, find.text('Braking System').last);
    await _tap(tester, find.text('Shop (optional)'));
    await _tap(tester, find.text('Fast Fix').last);
    await tester.enterText(find.widgetWithText(TextField, 'Odometer'), '52000');
    await tester.enterText(find.widgetWithText(TextField, 'Cost'), '1500');
    await _tap(tester, find.widgetWithText(FilledButton, 'Save repair'));

    final saved = app.repositories.repairs.repairs['c1']!.single;
    expect(saved.shopId, app.repositories.shops.shops.single.id);
    expect(find.text('Brake pads'), findsOneWidget);
    expect(find.textContaining('Fast Fix'), findsOneWidget);

    // 3. Search by shop name; switching tabs keeps the search.
    await tester.enterText(
      find.widgetWithText(TextField, 'Search by title or shop'),
      'fast',
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(Tab, 'Shops'));
    await _tap(tester, find.widgetWithText(Tab, 'Repairs'));
    expect(find.text('fast'), findsOneWidget);
    expect(find.text('Brake pads'), findsOneWidget);
    await _tap(tester, find.text('Clear filters'));

    // 4. Delete the shop: the repair stays, without the shop's name.
    await _tap(tester, find.widgetWithText(Tab, 'Shops'));
    await _tap(tester, find.text('Fast Fix'));
    await _tap(tester, find.text('Delete shop'));
    await _tap(tester, find.text('Delete'));
    expect(app.repositories.shops.shops, isEmpty);
    expect(app.repositories.repairs.repairs['c1'], hasLength(1));
    await _tap(tester, find.widgetWithText(Tab, 'Repairs'));
    expect(find.text('Brake pads'), findsOneWidget);
    expect(find.textContaining('Fast Fix'), findsNothing);

    // 5. Home shows it as the last repair.
    await _tap(tester, _navItem('Home'));
    expect(find.text('Last repair'), findsOneWidget);
    expect(find.text('Brake pads'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
