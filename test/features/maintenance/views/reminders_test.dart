import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/features/maintenance/controllers/categories_controller.dart';
import 'package:car_maintenance/features/maintenance/controllers/reminders_controller.dart';
import 'package:car_maintenance/features/maintenance/views/maintenance_view.dart';
import 'package:car_maintenance/features/maintenance/views/part_details_view.dart';
import 'package:car_maintenance/features/maintenance/views/reminders_view.dart';
import 'package:car_maintenance/features/maintenance/widgets/category_card.dart';
import 'package:car_maintenance/features/maintenance/widgets/reminder_tile.dart';
import 'package:car_maintenance/features/maintenance/widgets/reminders_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_maintenance_repositories.dart';
import 'maintenance_test_app.dart';

void main() {
  late FakeMaintenanceRepositories repos;

  // On testCar (52,000 km, 400 km/week, today 1 Jun 2026).
  final parts = [
    testPart('Green late', BuiltInCategories.brakes, lastChange: 51000),
    testPart('Red', BuiltInCategories.oilFilter, lastChange: 46000),
    testPart('Green soon', BuiltInCategories.tyres),
    testPart('Orange', BuiltInCategories.suspension, lastChange: 47400),
    testPart(
      'Time red',
      BuiltInCategories.electricalAc,
      intervalKm: null,
      intervalMonths: 3,
      lastChangeDate: DateTime(2026, 1, 1),
    ),
  ];

  setUp(() => repos = FakeMaintenanceRepositories());

  /// Sends the car and [parts], then lets every controller get them.
  Future<void> sendData(WidgetTester tester) async {
    repos.emitCar(testCar());
    await tester.pump();
    repos.emitParts('car1', parts);
    repos.emitCategories('car1', const []);
    await tester.pump();
    await tester.pump();
  }

  RemindersController remindersController({String? initialCategory}) =>
      RemindersController(
        selectedCar: repos,
        parts: repos,
        categories: repos,
        now: () => testToday,
        initialCategory: initialCategory,
      );

  Future<void> pumpMaintenanceTab(WidgetTester tester) async {
    await pumpMaintenanceApp(
      tester,
      home: const MaintenanceScreen(),
      providers: [
        ChangeNotifierProvider(
          create: (_) => CategoriesController(
            selectedCar: repos,
            parts: repos,
            categories: repos,
            now: () => testToday,
          ),
        ),
        ChangeNotifierProvider(create: (_) => remindersController()),
      ],
    );
    await sendData(tester);
  }

  Finder inSection(Finder finder) =>
      find.descendant(of: find.byType(RemindersSection), matching: finder);

  bool chipSelected(WidgetTester tester, String label) => tester
      .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
      .selected;

  group('Maintenance tab section', () {
    testWidgets('shows chips with counts and the 3 most urgent', (
      tester,
    ) async {
      await pumpMaintenanceTab(tester);

      expect(inSection(find.text('Reminders')), findsOneWidget);
      expect(inSection(find.text('See all')), findsOneWidget);
      for (final label in [
        'All (5)',
        'Oil & Filter (1)',
        'Tyres (1)',
        'Braking System (1)',
        'Suspension (1)',
        'Electrical & A/C (1)',
      ]) {
        expect(find.widgetWithText(ChoiceChip, label), findsOneWidget);
      }
      expect(chipSelected(tester, 'All (5)'), isTrue);
      expect(inSection(find.byType(ReminderTile)), findsNWidgets(3));
      expect(inSection(find.text('Part Time red')), findsOneWidget);
      expect(inSection(find.text('Part Red')), findsOneWidget);
      expect(inSection(find.text('Part Orange')), findsOneWidget);
    });

    testWidgets('tapping a chip filters the reminders', (tester) async {
      await pumpMaintenanceTab(tester);

      final chip = find.widgetWithText(ChoiceChip, 'Braking System (1)');
      // The chip row scrolls sideways; bring the chip on screen first.
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pump();

      expect(chipSelected(tester, 'Braking System (1)'), isTrue);
      expect(chipSelected(tester, 'All (5)'), isFalse);
      expect(inSection(find.byType(ReminderTile)), findsOneWidget);
      expect(inSection(find.text('Part Green late')), findsOneWidget);
    });

    testWidgets('tapping a category card selects its chip', (tester) async {
      await pumpMaintenanceTab(tester);

      await tester.tap(
        find.ancestor(
          of: find.text('Tyres'),
          matching: find.byType(CategoryCard),
        ),
      );
      await tester.pumpAndSettle();

      expect(chipSelected(tester, 'Tyres (1)'), isTrue);
      expect(inSection(find.byType(ReminderTile)), findsOneWidget);
      expect(inSection(find.text('Part Green soon')), findsOneWidget);
    });

    testWidgets('hidden while the car has no parts', (tester) async {
      await pumpMaintenanceApp(
        tester,
        home: const MaintenanceScreen(),
        providers: [
          ChangeNotifierProvider(
            create: (_) => CategoriesController(
              selectedCar: repos,
              parts: repos,
              categories: repos,
            ),
          ),
          ChangeNotifierProvider(create: (_) => remindersController()),
        ],
      );
      repos.emitCar(testCar());
      await tester.pump();
      repos.emitParts('car1', const []);
      repos.emitCategories('car1', const []);
      await tester.pump();
      await tester.pump();

      expect(find.text('Reminders'), findsNothing);
      expect(find.byType(ChoiceChip), findsNothing);
    });
  });

  group('See all screen', () {
    Future<void> pumpRemindersScreen(
      WidgetTester tester, {
      String? initialCategory,
    }) async {
      await pumpMaintenanceApp(
        tester,
        home: const RemindersScreen(),
        providers: [
          ChangeNotifierProvider(
            create: (_) =>
                remindersController(initialCategory: initialCategory),
          ),
        ],
      );
      await sendData(tester);
    }

    testWidgets('lists every reminder, red, orange, green, soonest first', (
      tester,
    ) async {
      await pumpRemindersScreen(tester);

      final names = [
        for (final id in [
          'Time red',
          'Red',
          'Orange',
          'Green soon',
          'Green late',
        ])
          'Part $id',
      ];
      final tops = [
        for (final name in names) tester.getTopLeft(find.text(name)).dy,
      ];
      for (var i = 1; i < tops.length; i++) {
        expect(tops[i], greaterThan(tops[i - 1]), reason: names[i]);
      }
    });

    testWidgets('each card shows its text and a bar matching usedPercent', (
      tester,
    ) async {
      await pumpRemindersScreen(tester);

      Finder tileOf(String name) => find.ancestor(
        of: find.text(name),
        matching: find.byType(ReminderTile),
      );
      LinearProgressIndicator barOf(String name) =>
          tester.widget<LinearProgressIndicator>(
            find.descendant(
              of: tileOf(name),
              matching: find.byType(LinearProgressIndicator),
            ),
          );

      expect(
        find.descendant(
          of: tileOf('Part Green soon'),
          matching: find.text('Due in about 53 days (3,000 km left)'),
        ),
        findsOneWidget,
      );
      expect(barOf('Part Green soon').value, closeTo(0.4, 1e-9));
      expect(
        find.descendant(
          of: tileOf('Part Time red'),
          matching: find.text('Due now (time limit passed)'),
        ),
        findsOneWidget,
      );
      expect(barOf('Part Time red').value, 1.0);
      expect(
        find.descendant(
          of: tileOf('Part Red'),
          matching: find.text('Due now (1,000 km over)'),
        ),
        findsOneWidget,
      );
      // 5,400 of 5,000 km: capped at 100%.
      expect(barOf('Part Red').value, 1.0);
      // 4,600 of 5,000 km.
      expect(barOf('Part Orange').value, closeTo(0.92, 1e-9));
    });

    testWidgets('opens on the chip it was given', (tester) async {
      await pumpRemindersScreen(
        tester,
        initialCategory: BuiltInCategories.suspension,
      );
      expect(chipSelected(tester, 'Suspension (1)'), isTrue);
      expect(find.byType(ReminderTile), findsOneWidget);
    });

    testWidgets('Arabic, 320 wide: nothing overflows', (tester) async {
      await pumpMaintenanceApp(
        tester,
        home: const RemindersScreen(),
        providers: [
          ChangeNotifierProvider(create: (_) => remindersController()),
        ],
        language: 'ar',
        width: 320,
      );
      await sendData(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('التذكيرات'), findsOneWidget);
      expect(find.widgetWithText(ChoiceChip, 'الكل (5)'), findsOneWidget);
      expect(
        find.widgetWithText(ChoiceChip, 'نظام الفرامل (1)'),
        findsOneWidget,
      );
    });
  });

  testWidgets('the routes: See all, then a reminder opens part details', (
    tester,
  ) async {
    // The real screens and routes, with the dev sample data.
    await pumpMaintenanceApp(
      tester,
      routes: AppRoutes.routes,
      initialRoute: AppRoutes.main,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maintenance'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.byType(RemindersView), findsOneWidget);
    expect(find.byType(ReminderTile), findsNWidgets(4));

    await tester.tap(find.text('Engine oil'));
    await tester.pumpAndSettle();
    expect(find.byType(PartDetailsView), findsOneWidget);
    expect(find.text('Part details'), findsOneWidget);
    expect(find.text('Engine oil'), findsOneWidget);
  });
}
