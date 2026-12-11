import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/features/maintenance/controllers/categories_controller.dart';
import 'package:car_maintenance/features/maintenance/controllers/reminders_controller.dart';

import '../fakes/in_memory_maintenance_data.dart';

import 'package:car_maintenance/features/maintenance/views/maintenance_view.dart';
import 'package:car_maintenance/features/maintenance/widgets/category_card.dart';
import 'package:car_maintenance/features/maintenance/widgets/category_grid.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_maintenance_repositories.dart';
import 'maintenance_test_app.dart';

void main() {
  late InMemoryMaintenanceData data;

  /// The Maintenance tab on in-memory data (applies every change): a custom
  /// "Battery" category with 2 parts, and one brake part.
  Future<void> pumpTab(
    WidgetTester tester, {
    String language = 'en',
    ThemeData? theme,
    double width = 412,
  }) async {
    data = InMemoryMaintenanceData(
      car: testCar(),
      categories: const [Category(id: 'c1', name: 'Battery')],
      parts: [
        testPart('b1', 'c1').copyWith(name: 'Battery cells'),
        testPart('b2', 'c1').copyWith(name: 'Terminals'),
        testPart('pads', BuiltInCategories.brakes),
      ],
    );
    await pumpMaintenanceApp(
      tester,
      home: const MaintenanceScreen(),
      providers: [
        ChangeNotifierProvider(
          create: (_) => CategoriesController(
            selectedCar: data,
            parts: data,
            categories: data,
            now: () => testToday,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RemindersController(
            selectedCar: data,
            parts: data,
            categories: data,
            now: () => testToday,
          ),
        ),
      ],
      language: language,
      theme: theme,
      width: width,
    );
    await tester.pumpAndSettle();
  }

  Finder inGrid(Finder finder) =>
      find.descendant(of: find.byType(CategoryGrid), matching: finder);

  Finder card(String name) => find.ancestor(
    of: inGrid(find.text(name)),
    matching: find.byType(CategoryCard),
  );

  Future<void> openMenu(WidgetTester tester, String category, String tooltip) =>
      tester
          .tap(
            find.descendant(
              of: card(category),
              matching: find.byTooltip(tooltip),
            ),
          )
          .then((_) => tester.pumpAndSettle());

  Finder dialogButton(String label) => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.widgetWithText(TextButton, label),
  );

  testWidgets('only custom categories have Rename and Delete', (tester) async {
    await pumpTab(tester);

    expect(find.byTooltip('Category options'), findsOneWidget);
    expect(
      find.descendant(
        of: card('Battery'),
        matching: find.byTooltip('Category options'),
      ),
      findsOneWidget,
    );
    for (final name in [
      'Oil & Filter',
      'Tyres',
      'Braking System',
      'Motor Service',
      'Suspension',
      'Electrical & A/C',
    ]) {
      expect(
        find.descendant(of: card(name), matching: find.byType(PopupMenuButton)),
        findsNothing,
        reason: name,
      );
    }

    await openMenu(tester, 'Battery', 'Category options');
    expect(find.text('Rename'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
  });

  for (final (language, t) in [
    (
      'en',
      (
        add: 'Add category',
        title: 'New category',
        save: 'Save',
        empty: 'Enter a name',
        noParts: 'No parts yet',
        added: 'Category added',
      ),
    ),
    (
      'ar',
      (
        add: 'إضافة فئة',
        title: 'فئة جديدة',
        save: 'حفظ',
        empty: 'أدخل اسمًا',
        noParts: 'لا توجد قطع',
        added: 'تمت إضافة الفئة',
      ),
    ),
  ]) {
    testWidgets('$language: add a category; an empty name is refused', (
      tester,
    ) async {
      await pumpTab(tester, language: language);

      await tester.tap(find.widgetWithText(FilledButton, t.add));
      await tester.pumpAndSettle();
      expect(find.text(t.title), findsOneWidget);

      await tester.tap(dialogButton(t.save));
      await tester.pumpAndSettle();
      expect(find.text(t.empty), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Wipers',
      );
      await tester.tap(dialogButton(t.save));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text(t.added), findsOneWidget);
      expect(card('Wipers'), findsOneWidget);
      expect(
        find.descendant(
          of: card('Wipers'),
          matching: find.byIcon(Icons.build_rounded),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card('Wipers'), matching: find.text(t.noParts)),
        findsOneWidget,
      );
    });
  }

  testWidgets('a name the car already has is refused', (tester) async {
    await pumpTab(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Add category'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' battery');
    await tester.tap(dialogButton('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('This car already has a category with this name'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('a double tap on Save adds one category and closes the dialog', (
    tester,
  ) async {
    await pumpTab(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Add category'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Wipers');
    await tester.tap(dialogButton('Save'));
    await tester.tap(dialogButton('Save'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(MaintenanceScreen), findsOneWidget);
    final cards = find.text('Wipers');
    expect(cards, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rename starts with the name and changes the card', (
    tester,
  ) async {
    await pumpTab(tester);
    await openMenu(tester, 'Battery', 'Category options');
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();

    expect(find.text('Rename category'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Battery',
    );
    await tester.enterText(find.byType(TextField), 'Car battery');
    await tester.tap(dialogButton('Save'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(card('Car battery'), findsOneWidget);
    expect(inGrid(find.text('Battery')), findsNothing);
  });

  testWidgets('deleting a category with 2 parts removes both', (tester) async {
    await pumpTab(tester);
    expect(find.widgetWithText(ChoiceChip, 'All (3)'), findsOneWidget);

    await openMenu(tester, 'Battery', 'Category options');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Battery?'), findsOneWidget);
    expect(
      find.text("Its 2 parts will be deleted too. This can't be undone."),
      findsOneWidget,
    );

    // Cancel keeps it.
    await tester.tap(dialogButton('Cancel'));
    await tester.pumpAndSettle();
    expect(card('Battery'), findsOneWidget);

    await openMenu(tester, 'Battery', 'Category options');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(dialogButton('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Category deleted'), findsOneWidget);
    expect(card('Battery'), findsNothing);
    expect(find.text('Battery cells'), findsNothing);
    expect(find.text('Terminals'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'All (1)'), findsOneWidget);
  });

  for (final (name, theme) in [
    ('dark', AppTheme.dark),
    ('light', AppTheme.light),
  ]) {
    testWidgets('Arabic, $name, 320 wide: menu and dialogs fit', (
      tester,
    ) async {
      await pumpTab(tester, language: 'ar', theme: theme, width: 320);
      expect(tester.takeException(), isNull);

      await openMenu(tester, 'Battery', 'خيارات الفئة');
      expect(find.text('إعادة تسمية'), findsOneWidget);
      await tester.tap(find.text('حذف'));
      await tester.pumpAndSettle();
      expect(find.text('حذف Battery؟'), findsOneWidget);
      expect(
        find.text('ستُحذف القطعتان أيضًا. لا يمكن التراجع عن ذلك.'),
        findsOneWidget,
      );
      await tester.tap(dialogButton('إلغاء'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'إضافة فئة'));
      await tester.pumpAndSettle();
      await tester.tap(dialogButton('حفظ'));
      await tester.pumpAndSettle();
      expect(find.text('أدخل اسمًا'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
