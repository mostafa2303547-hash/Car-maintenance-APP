import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/features/maintenance/controllers/categories_controller.dart';
import 'package:car_maintenance/features/maintenance/controllers/part_details_controller.dart';
import 'package:car_maintenance/features/maintenance/controllers/part_form_controller.dart';
import 'package:car_maintenance/features/maintenance/controllers/reminders_controller.dart';
import 'package:car_maintenance/features/maintenance/temp_1_5/in_memory_maintenance_data.dart';
import 'package:car_maintenance/features/maintenance/views/maintenance_view.dart';
import 'package:car_maintenance/features/maintenance/views/part_details_view.dart';
import 'package:car_maintenance/features/maintenance/views/part_form_view.dart';
import 'package:car_maintenance/features/maintenance/widgets/category_card.dart';
import 'package:car_maintenance/features/maintenance/widgets/category_grid.dart';
import 'package:car_maintenance/features/maintenance/widgets/reminder_tile.dart';
import 'package:car_maintenance/features/maintenance/widgets/reminders_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_maintenance_repositories.dart';
import 'maintenance_test_app.dart';

void main() {
  setUpAll(initializeDateFormatting);

  // The text fields, in order.
  const nameField = 0;
  const intervalKmField = 1;
  const intervalMonthsField = 2;
  const odometerField = 3;
  const notifyField = 4;

  Finder field(int index) => find.byType(TextField).at(index);
  String textOf(WidgetTester tester, int index) =>
      tester.widget<TextField>(field(index)).controller!.text;

  group('the form alone (fake repositories)', () {
    late FakeMaintenanceRepositories repos;

    setUp(() => repos = FakeMaintenanceRepositories());

    Future<void> pumpForm(
      WidgetTester tester, {
      String? initialCategory,
      Part? part,
      List<Category> categories = const [],
      String language = 'en',
      ThemeData? theme,
      double width = 412,
    }) async {
      await pumpMaintenanceApp(
        tester,
        home: const PartFormScreen(),
        providers: [
          ChangeNotifierProvider(
            create: (_) => PartFormController(
              selectedCar: repos,
              parts: repos,
              categories: repos,
              initialCategory: initialCategory,
              part: part,
              now: () => testToday,
            ),
          ),
        ],
        language: language,
        theme: theme,
        width: width,
      );
      repos.emitCar(testCar());
      await tester.pump();
      repos.emitParts('car1', const []);
      repos.emitCategories('car1', categories);
      await tester.pump();
      await tester.pump();
    }

    Future<void> tapSave(WidgetTester tester, String label) async {
      await tester.tap(find.widgetWithText(FilledButton, label));
      await tester.pump();
    }

    testWidgets('adding from a category fills in only it and 10%', (
      tester,
    ) async {
      await pumpForm(tester, initialCategory: BuiltInCategories.brakes);

      expect(find.text('Add part'), findsOneWidget);
      expect(find.byTooltip('Delete part'), findsNothing);
      expect(find.text('Braking System'), findsOneWidget);
      expect(textOf(tester, notifyField), '10');
      for (final index in [
        nameField,
        intervalKmField,
        intervalMonthsField,
        odometerField,
      ]) {
        expect(textOf(tester, index), isEmpty);
      }
      expect(find.text('Current odometer: 52,000 km'), findsOneWidget);
      expect(find.text('Fill in one or both'), findsOneWidget);
    });

    testWidgets('editing starts with the part\'s values', (tester) async {
      await pumpForm(
        tester,
        part: testPart(
          'p1',
          BuiltInCategories.tyres,
          intervalMonths: 6,
        ).copyWith(name: 'Front tyres'),
      );

      expect(find.text('Edit part'), findsOneWidget);
      expect(find.byTooltip('Delete part'), findsOneWidget);
      expect(find.text('Tyres'), findsOneWidget);
      expect(textOf(tester, nameField), 'Front tyres');
      expect(textOf(tester, intervalKmField), '5000');
      expect(textOf(tester, intervalMonthsField), '6');
      expect(textOf(tester, odometerField), '50000');
      expect(find.text('Jan 1, 2026'), findsOneWidget);
    });

    // Every validation error, in both languages.
    for (final (language, t) in [
      (
        'en',
        (
          save: 'Save',
          name: "Enter the part's name",
          interval: 'Enter a distance interval, a time interval, or both',
          odometer: 'Enter the odometer at the last change',
          date: 'Choose the date of the last change',
          number: 'Enter a whole number above 0',
          above: "Can't be above the current odometer (52,000 km)",
          percent: 'Enter a number from 1 to 50',
          future: "The date can't be in the future",
          category: 'Choose a category',
        ),
      ),
      (
        'ar',
        (
          save: 'حفظ',
          name: 'أدخل اسم القطعة',
          interval: 'أدخل فاصلًا بالمسافة أو فاصلًا زمنيًا أو كليهما',
          odometer: 'أدخل قراءة العداد عند آخر تغيير',
          date: 'اختر تاريخ آخر تغيير',
          number: 'أدخل عددًا صحيحًا أكبر من 0',
          above: 'لا يمكن أن تتجاوز العداد الحالي (52,000 كم)',
          percent: 'أدخل رقمًا من 1 إلى 50',
          future: 'لا يمكن أن يكون التاريخ في المستقبل',
          category: 'اختر فئة',
        ),
      ),
    ]) {
      testWidgets('$language: an empty form shows its errors', (tester) async {
        await pumpForm(
          tester,
          initialCategory: BuiltInCategories.brakes,
          language: language,
        );
        expect(find.text(t.name), findsNothing);

        await tapSave(tester, t.save);

        expect(find.text(t.name), findsOneWidget);
        // Once, under the two interval fields.
        expect(find.text(t.interval), findsOneWidget);
        expect(find.text(t.odometer), findsOneWidget);
        expect(find.text(t.date), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(repos.addedParts, isEmpty);
      });

      testWidgets('$language: wrong values show their errors', (tester) async {
        await pumpForm(
          tester,
          initialCategory: BuiltInCategories.brakes,
          language: language,
        );
        await tester.enterText(field(intervalKmField), '0');
        await tester.enterText(field(odometerField), '60000');
        await tester.enterText(field(notifyField), '51');
        await tapSave(tester, t.save);

        expect(find.text(t.number), findsOneWidget);
        expect(find.text(t.above), findsOneWidget);
        expect(find.text(t.percent), findsOneWidget);
        expect(find.text(t.interval), findsNothing);

        // Fixing a value clears its error at once.
        await tester.enterText(field(odometerField), '52000');
        await tester.pump();
        expect(find.text(t.above), findsNothing);
      });

      testWidgets('$language: a future date and a deleted category', (
        tester,
      ) async {
        await pumpForm(
          tester,
          part: testPart(
            'p1',
            'deleted-category',
            lastChangeDate: DateTime(2026, 6, 2),
          ),
          language: language,
        );
        await tapSave(tester, t.save);

        expect(find.text(t.future), findsOneWidget);
        expect(find.text(t.category), findsOneWidget);
        expect(repos.updatedParts, isEmpty);
      });
    }

    for (final (name, theme) in [
      ('dark', AppTheme.dark),
      ('light', AppTheme.light),
    ]) {
      testWidgets('Arabic, $name, 320 wide: right to left, no overflow', (
        tester,
      ) async {
        await pumpForm(
          tester,
          part: testPart(
            'p1',
            'c1',
            intervalMonths: 12,
          ).copyWith(name: 'بطارية السيارة الأصلية'),
          categories: const [
            Category(id: 'c1', name: 'البطارية والإضاءة الداخلية والخارجية'),
          ],
          language: 'ar',
          theme: theme,
          width: 320,
        );
        await tester.enterText(field(odometerField), '60000');
        await tapSave(tester, 'حفظ');

        expect(tester.takeException(), isNull);
        expect(find.text('تعديل القطعة'), findsOneWidget);
        expect(find.byTooltip('حذف القطعة'), findsOneWidget);
        expect(find.text('حفظ'), findsOneWidget);
        // The label sits at the start of the field: on the right.
        final fieldBox = tester.getRect(field(nameField));
        expect(
          tester.getCenter(find.text('اسم القطعة')).dx,
          greaterThan(fieldBox.center.dx),
        );
      });
    }
  });

  group('with the screens (in-memory data)', () {
    late InMemoryMaintenanceData data;

    final brakePads = testPart(
      'pads',
      BuiltInCategories.brakes,
      lastChange: 51000,
    ).copyWith(name: 'Brake pads');

    /// The Maintenance tab, with the part form and part details routes, on
    /// in-memory data that applies every save and delete.
    Future<void> pumpTab(WidgetTester tester) async {
      data = InMemoryMaintenanceData(car: testCar(), parts: [brakePads]);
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
        routes: {
          AppRoutes.partForm: (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments!
                    as PartFormArguments;
            return ChangeNotifierProvider(
              create: (_) => PartFormController(
                selectedCar: data,
                parts: data,
                categories: data,
                initialCategory: args.category,
                part: args.part,
                now: () => testToday,
              ),
              child: const PartFormScreen(),
            );
          },
          AppRoutes.partDetails: (context) => ChangeNotifierProvider(
            create: (_) => PartDetailsController(
              partId: ModalRoute.of(context)!.settings.arguments! as String,
              selectedCar: data,
              parts: data,
              categories: data,
              now: () => testToday,
            ),
            child: const PartDetailsScreen(),
          ),
        },
      );
      await tester.pumpAndSettle();
    }

    Finder card(String category) => find.ancestor(
      of: find.descendant(
        of: find.byType(CategoryGrid),
        matching: find.text(category),
      ),
      matching: find.byType(CategoryCard),
    );

    Future<void> openBrakePadsForm(WidgetTester tester) async {
      await tester.tap(
        find.descendant(
          of: find.byType(ReminderTile),
          matching: find.text('Brake pads'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OutlinedButton, 'Edit'));
      await tester.pumpAndSettle();
      expect(find.byType(PartFormScreen), findsOneWidget);
    }

    testWidgets('a saved part appears in its category card', (tester) async {
      await pumpTab(tester);
      expect(
        find.descendant(of: card('Tyres'), matching: find.text('No parts yet')),
        findsOneWidget,
      );

      await tester.tap(
        find.descendant(of: card('Tyres'), matching: find.text('Add part')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PartFormScreen), findsOneWidget);
      expect(find.text('Tyres'), findsOneWidget);

      await tester.enterText(field(nameField), 'Front tyres');
      await tester.enterText(field(intervalKmField), '5000');
      await tester.enterText(field(odometerField), '50000');
      // The date picker opens on today (1 Jun 2026); later days are off.
      await tester.tap(find.byIcon(Icons.calendar_today_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('May 15, 2026'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.byType(PartFormScreen), findsNothing);
      expect(find.text('Part saved'), findsOneWidget);
      expect(
        find.descendant(
          of: card('Tyres'),
          matching: find.text('Due in about 53 days (3,000 km left)'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card('Tyres'), matching: find.text('Add part')),
        findsNothing,
      );
    });

    testWidgets('a selected chip offers Add part for its category', (
      tester,
    ) async {
      await pumpTab(tester);
      final section = find.byType(RemindersSection);
      expect(
        find.descendant(of: section, matching: find.text('Add part')),
        findsNothing,
      );

      await tester.tap(card('Braking System'));
      await tester.pumpAndSettle();
      final addPart = find.descendant(
        of: section,
        matching: find.text('Add part'),
      );
      expect(addPart, findsOneWidget);

      await tester.tap(addPart);
      await tester.pumpAndSettle();
      expect(find.byType(PartFormScreen), findsOneWidget);
      expect(find.text('Braking System'), findsOneWidget);
      expect(textOf(tester, nameField), isEmpty);
    });

    testWidgets('Edit on part details, then the new name shows', (
      tester,
    ) async {
      await pumpTab(tester);
      await openBrakePadsForm(tester);
      expect(textOf(tester, nameField), 'Brake pads');

      await tester.enterText(field(nameField), 'Rear brake pads');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.byType(PartDetailsScreen), findsOneWidget);
      expect(find.text('Rear brake pads'), findsOneWidget);
      expect(find.text('Brake pads'), findsNothing);
    });

    testWidgets('delete asks first, then removes the part', (tester) async {
      await pumpTab(tester);
      await openBrakePadsForm(tester);

      await tester.tap(find.byTooltip('Delete part'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Brake pads?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(PartFormScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Delete part'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      // The form and part details both close.
      expect(find.byType(PartFormScreen), findsNothing);
      expect(find.byType(PartDetailsScreen), findsNothing);
      expect(find.byType(MaintenanceScreen), findsOneWidget);
      expect(find.text('Part deleted'), findsOneWidget);
      expect(
        find.descendant(
          of: card('Braking System'),
          matching: find.text('No parts yet'),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('the real route: Add part on an empty card opens the form', (
    tester,
  ) async {
    await pumpMaintenanceApp(
      tester,
      routes: AppRoutes.routes,
      initialRoute: AppRoutes.main,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maintenance'));
    await tester.pumpAndSettle();

    // Tyres has no parts in the dev sample data.
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text('Tyres'),
          matching: find.byType(CategoryCard),
        ),
        matching: find.text('Add part'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PartFormView), findsOneWidget);
    expect(find.text('Tyres'), findsOneWidget);
  });

  testWidgets('the real route: Edit on part details opens the form', (
    tester,
  ) async {
    await pumpMaintenanceApp(
      tester,
      routes: AppRoutes.routes,
      initialRoute: AppRoutes.main,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maintenance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Engine oil'));
    await tester.pumpAndSettle();
    expect(find.byType(PartDetailsView), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Edit'));
    await tester.pumpAndSettle();
    expect(find.byType(PartFormView), findsOneWidget);
    expect(find.text('Edit part'), findsOneWidget);
    expect(textOf(tester, nameField), 'Engine oil');
  });
}
