// Integration tests: Sherif's maintenance and reminders (module 3) inside
// Eyad's app (module 2). Each test signs in with the fakes, opens the real
// routes from the app shell and goes across both modules: Home's Upcoming
// card, the Maintenance tab, See all, part details, the part form, the car
// switcher and the car form. Dates are relative to today, because the
// screens read the real clock.
import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/core/widgets/adaptive/adaptive.dart';
import 'package:car_maintenance/features/cars/views/car_form_view.dart';
import 'package:car_maintenance/features/maintenance/views/maintenance_view.dart';
import 'package:car_maintenance/features/maintenance/views/part_details_view.dart';
import 'package:car_maintenance/features/maintenance/views/part_form_view.dart';
import 'package:car_maintenance/features/maintenance/views/reminders_view.dart';
import 'package:car_maintenance/features/maintenance/widgets/category_card.dart';
import 'package:car_maintenance/features/maintenance/widgets/maintenance_card.dart';
import 'package:car_maintenance/features/maintenance/widgets/picker_field.dart';
import 'package:car_maintenance/features/maintenance/widgets/reminder_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../helpers/pump_app.dart';

final _now = DateTime.now();
final _today = DateTime(_now.year, _now.month, _now.day);

/// A car read today, so "days left" does not depend on when tests run.
Car _car(String id, String name, {int km = 52000, int? weeklyKm = 400}) => Car(
  id: id,
  name: name,
  currentOdometer: km,
  lastReadingDate: _today,
  weeklyKm: weeklyKm,
  createdAt: DateTime(2026, 1, 1),
);

Part _part(
  String id,
  String name,
  String category, {
  int? intervalKm = 5000,
  int lastChange = 50000,
}) => Part(
  id: id,
  name: name,
  category: category,
  intervalKm: intervalKm,
  lastChangeOdometer: lastChange,
  lastChangeDate: _today.subtract(const Duration(days: 30)),
);

/// CLAUDE.md's required case: 50,000 + 5,000 km, read at 52,000 km today,
/// 400 km a week.
final _oil = _part('oil', 'Engine oil', BuiltInCategories.oilFilter);

const _requiredText = 'Due in about 53 days (3,000 km left)';

Future<TestApp> _pumpShell(
  WidgetTester tester, {
  List<Car>? cars,
  List<(String, Part)> parts = const [],
  List<(String, Category)> categories = const [],
  String language = 'en',
  TargetPlatform platform = TargetPlatform.android,
  ThemeData? theme,
}) => pumpApp(
  tester,
  initialRoute: AppRoutes.main,
  cars: cars ?? [_car('c1', 'Corolla')],
  parts: parts,
  categories: categories,
  language: language,
  platform: platform,
  theme: theme,
  size: const Size(412, 915),
);

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Finder _categoryCard(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(CategoryCard));

/// Scrolls the screen's page (not a chip row) until [finder] shows.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  // On a phone the keyboard stays up after typing and covers the form;
  // close it first, as the user would.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    finder,
    300,
    scrollable: find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  // Built is not enough: bring it to the middle, clear of the top bar and
  // the tab bar.
  await Scrollable.ensureVisible(tester.element(finder.first), alignment: 0.5);
  await tester.pumpAndSettle();
}

/// Lets an iOS glass toast run out.
Future<void> _settleToasts(WidgetTester tester) =>
    tester.pumpAndSettle(const Duration(seconds: 4));

void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('Home and Maintenance show the same calculated reminder', (
    tester,
  ) async {
    await _pumpShell(tester, parts: [('c1', _oil)]);

    // Home's Upcoming card now comes from ReminderCalculator.
    expect(find.text('Engine oil'), findsOneWidget);
    expect(find.text(_requiredText), findsOneWidget);
    expect(find.text('Not yet due'), findsOneWidget);

    await _openTab(tester, 'Maintenance');
    expect(find.byType(MaintenanceScreen), findsOneWidget);
    // The category card and the reminders section say the same.
    expect(
      find.descendant(
        of: _categoryCard('Oil & Filter'),
        matching: find.text(_requiredText),
      ),
      findsOneWidget,
    );
    await _scrollTo(tester, find.byType(ReminderTile));
    expect(
      find.descendant(
        of: find.byType(ReminderTile),
        matching: find.text(_requiredText),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home See all opens the reminders list, then part details', (
    tester,
  ) async {
    await _pumpShell(
      tester,
      parts: [
        ('c1', _oil),
        (
          'c1',
          _part(
            'pads',
            'Brake pads',
            BuiltInCategories.brakes,
            lastChange: 46000,
          ),
        ),
      ],
    );
    // Most urgent first on Home too.
    expect(
      tester.getTopLeft(find.text('Brake pads')).dy,
      lessThan(tester.getTopLeft(find.text('Engine oil')).dy),
    );

    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.byType(RemindersView), findsOneWidget);
    expect(find.byType(ReminderTile), findsNWidgets(2));

    await tester.tap(find.text('Engine oil'));
    await tester.pumpAndSettle();
    expect(find.byType(PartDetailsView), findsOneWidget);
    expect(find.text('54,500 km'), findsOneWidget);

    // Back to Home through both screens.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text(_requiredText), findsOneWidget);
  });

  testWidgets('a part added on Maintenance shows up on Home', (tester) async {
    final app = await _pumpShell(tester);
    expect(find.text('No reminders yet'), findsOneWidget);

    await _openTab(tester, 'Maintenance');
    await tester.tap(
      find.descendant(
        of: _categoryCard('Tyres'),
        matching: find.text('Add part'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PartFormView), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Front tyres');
    await tester.enterText(fields.at(1), '40000');
    await tester.enterText(fields.at(3), '50000');
    final dateField = find.byType(PickerField).last;
    await _scrollTo(tester, dateField);
    await tester.tap(dateField);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.byType(PartFormView), findsNothing);
    expect(find.text('Part saved'), findsOneWidget);
    expect(
      app.repositories.maintenance.partsOf('c1').single.name,
      'Front tyres',
    );
    expect(
      find.descendant(
        of: _categoryCard('Tyres'),
        matching: find.text('Not yet due'),
      ),
      findsOneWidget,
    );

    await _openTab(tester, 'Home');
    expect(find.text('Front tyres'), findsOneWidget);
    expect(find.text('No reminders yet'), findsNothing);
  });

  testWidgets('Mark as changed on part details resets Home\'s reminder', (
    tester,
  ) async {
    final dueOil = _part(
      'oil',
      'Engine oil',
      BuiltInCategories.oilFilter,
      lastChange: 46000,
    );
    await _pumpShell(tester, parts: [('c1', dueOil)]);
    expect(find.text('Due now (1,000 km over)'), findsOneWidget);

    await _openTab(tester, 'Maintenance');
    await _scrollTo(tester, find.byType(ReminderTile));
    await tester.tap(find.byType(ReminderTile));
    await tester.pumpAndSettle();
    await _scrollTo(
      tester,
      find.widgetWithText(FilledButton, 'Mark as changed'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Mark as changed'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Mark as changed'));
    await tester.pumpAndSettle();
    expect(find.text('Marked as changed'), findsOneWidget);
    // 5,000 km at 400 km a week: 87.5 days, rounded up.
    const fresh = 'Due in about 88 days (5,000 km left)';
    expect(find.text(fresh), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await _openTab(tester, 'Home');
    expect(find.text(fresh), findsOneWidget);
    expect(find.text('Due now (1,000 km over)'), findsNothing);
  });

  testWidgets('the car switcher on Maintenance changes every tab', (
    tester,
  ) async {
    await _pumpShell(
      tester,
      cars: [_car('c1', 'Corolla'), _car('c2', 'Lancer', km: 120000)],
      parts: [
        ('c1', _oil),
        (
          'c2',
          _part(
            'belt',
            'Timing belt',
            BuiltInCategories.motorService,
            intervalKm: 60000,
            lastChange: 100000,
          ),
        ),
      ],
    );
    await _openTab(tester, 'Maintenance');
    expect(find.text('Corolla'), findsWidgets);
    await _scrollTo(tester, find.text('Engine oil'));

    await tester.tap(find.byTooltip('Switch car'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lancer').last);
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Timing belt'));
    expect(find.text('Engine oil'), findsNothing);
    expect(
      find.descendant(
        of: _categoryCard('Oil & Filter'),
        matching: find.text('No parts yet'),
      ),
      findsOneWidget,
    );

    await _openTab(tester, 'Home');
    expect(find.text('Lancer'), findsWidgets);
    expect(find.text('Timing belt'), findsOneWidget);
  });

  testWidgets('deleting a custom category also clears it from Home', (
    tester,
  ) async {
    final app = await _pumpShell(
      tester,
      categories: [('c1', const Category(id: 'gear', name: 'Gearbox'))],
      parts: [('c1', _part('atf', 'Gearbox oil', 'gear', lastChange: 46000))],
    );
    expect(find.text('Gearbox oil'), findsOneWidget);

    await _openTab(tester, 'Maintenance');
    await _scrollTo(tester, _categoryCard('Gearbox'));
    await tester.tap(
      find.descendant(
        of: _categoryCard('Gearbox'),
        matching: find.byTooltip('Category options'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(
      find.text("Its part will be deleted too. This can't be undone."),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(app.repositories.maintenance.partsOf('c1'), isEmpty);

    await _openTab(tester, 'Home');
    expect(find.text('Gearbox oil'), findsNothing);
    expect(find.text('No reminders yet'), findsOneWidget);
  });

  testWidgets('with no car, Maintenance opens the module 2 car form', (
    tester,
  ) async {
    await _pumpShell(tester, cars: const []);
    await _openTab(tester, 'Maintenance');
    expect(find.text('Add your first car'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Add car'));
    await tester.pumpAndSettle();
    expect(find.byType(CarFormView), findsOneWidget);
  });

  // Every Sherif screen in both looks, both languages and both themes.
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final (language, theme, themeName) in [
      ('en', AppTheme.dark, 'dark'),
      ('ar', AppTheme.light, 'light'),
    ]) {
      testWidgets(
        '${platform.name}, $language, $themeName: maintenance screens fit '
        'and take the platform look',
        (tester) async {
          await _pumpShell(
            tester,
            language: language,
            platform: platform,
            theme: theme,
            categories: [
              ('c1', const Category(id: 'gear', name: 'Gearbox and clutch')),
            ],
            parts: [
              ('c1', _oil),
              ('c1', _part('atf', 'Gearbox oil', 'gear', lastChange: 46000)),
            ],
          );
          final ios = platform == TargetPlatform.iOS;
          final maintenanceLabel = language == 'en' ? 'Maintenance' : 'الصيانة';
          await _openTab(tester, maintenanceLabel);
          expect(tester.takeException(), isNull);

          // Cards: glass on iOS, solid on Android, like Home's.
          final card = find.byType(MaintenanceCard).first;
          expect(
            find.descendant(of: card, matching: find.byType(GlassSurface)),
            ios ? findsOneWidget : findsNothing,
          );
          if (language == 'ar') {
            expect(Directionality.of(tester.element(card)), TextDirection.rtl);
          }

          // See all, part details, then the edit form.
          await _scrollTo(tester, find.text('Engine oil'));
          await tester.tap(find.text('Engine oil'));
          await tester.pumpAndSettle();
          expect(find.byType(PartDetailsView), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.tap(find.byIcon(Icons.edit_rounded).first);
          await tester.pumpAndSettle();
          expect(find.byType(PartFormView), findsOneWidget);
          expect(tester.takeException(), isNull);
          // iOS saves from the glass bar's check as well.
          expect(
            find.byIcon(Icons.check_rounded),
            ios ? findsOneWidget : findsNothing,
          );
        },
      );
    }
  }

  testWidgets('iOS: adding a category uses the glass dialog and toast', (
    tester,
  ) async {
    final app = await _pumpShell(tester, platform: TargetPlatform.iOS);
    await _openTab(tester, 'Maintenance');
    await _scrollTo(tester, find.text('Add category'));
    await tester.tap(find.text('Add category'));
    await tester.pumpAndSettle();
    expect(find.text('New category'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.enterText(find.byType(TextField), 'Wipers');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Category added'), findsOneWidget);
    await _settleToasts(tester);
    expect(_categoryCard('Wipers'), findsOneWidget);
    expect(app.repositories.maintenance.partsOf('c1'), isEmpty);
  });
}
