import 'package:car_maintenance/core/utils/app_localizations_delegates.dart';
import 'package:car_maintenance/core/controllers/language_controller.dart';
import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/features/maintenance/controllers/categories_controller.dart';
import 'package:car_maintenance/features/maintenance/controllers/reminders_controller.dart';
import 'package:car_maintenance/features/maintenance/views/maintenance_view.dart';
import 'package:car_maintenance/features/maintenance/widgets/category_card.dart';
import 'package:car_maintenance/features/maintenance/widgets/category_grid.dart';
import 'package:car_maintenance/features/maintenance/widgets/reminders_section.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_maintenance_repositories.dart';

void main() {
  late FakeMaintenanceRepositories repos;

  setUp(() => repos = FakeMaintenanceRepositories());

  /// The Maintenance screen with [car], [parts] and [categories], in
  /// [language] and [theme], on a screen [width] wide (tall enough to build
  /// every card).
  Future<void> pumpScreen(
    WidgetTester tester, {
    Car? car,
    List<Part> parts = const [],
    List<Category> categories = const [],
    String language = 'en',
    ThemeData? theme,
    double width = 412,
    double height = 2400,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) =>
                LanguageController(prefs, deviceLanguageCode: language),
          ),
          ChangeNotifierProvider(
            create: (_) => CategoriesController(
              selectedCar: repos,
              parts: repos,
              categories: repos,
              now: () => testToday,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => RemindersController(
              selectedCar: repos,
              parts: repos,
              categories: repos,
              now: () => testToday,
            ),
          ),
        ],
        child: MaterialApp(
          theme: theme ?? AppTheme.dark,
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          // The same delegates as main.dart.
          localizationsDelegates: appLocalizationsDelegates,
          home: const MaintenanceScreen(),
        ),
      ),
    );
    repos.emitCar(car);
    await tester.pump();
    if (car != null) {
      repos.emitParts(car.id, parts);
      repos.emitCategories(car.id, categories);
      await tester.pump();
      // The reminders section's controller is created once the grid shows;
      // one more frame lets its data arrive.
      await tester.pump();
    }
  }

  Finder cardOf(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(CategoryCard));

  /// [text] inside the category grid (the reminders section repeats it).
  Finder inGrid(String text) =>
      find.descendant(of: find.byType(CategoryGrid), matching: find.text(text));

  testWidgets('an empty car: every category says "No parts yet"', (
    tester,
  ) async {
    await pumpScreen(tester, car: testCar());

    expect(find.text('Vehicle status'), findsOneWidget);
    expect(find.byType(CategoryCard), findsNWidgets(6));
    expect(find.text('No parts yet'), findsNWidgets(6));
    expect(find.text('Add part'), findsNWidgets(6));
  });

  testWidgets('a red and a green part: the category shows Due', (tester) async {
    await pumpScreen(
      tester,
      car: testCar(),
      parts: [
        testPart('green', BuiltInCategories.oilFilter),
        testPart('red', BuiltInCategories.oilFilter, lastChange: 46000),
      ],
    );

    final oil = cardOf('Oil & Filter');
    expect(
      find.descendant(of: oil, matching: find.text('Due')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: oil, matching: find.text('Due now (1,000 km over)')),
      findsOneWidget,
    );
    // A card with parts still offers Add part, for the next one.
    expect(
      find.descendant(of: oil, matching: find.text('Add part')),
      findsOneWidget,
    );
    expect(find.text('No parts yet'), findsNWidgets(5));
  });

  testWidgets('tapping a card from the top scrolls to its reminders', (
    tester,
  ) async {
    // A phone-sized screen: the reminders card starts below the grid, not
    // built yet (the page builds lazily).
    await pumpScreen(
      tester,
      car: testCar(),
      parts: [testPart('green', BuiltInCategories.oilFilter)],
      height: 800,
    );
    expect(find.byType(RemindersSection), findsNothing);

    await tester.tap(inGrid('Oil & Filter'));
    await tester.pumpAndSettle();

    final reminders = find.byType(RemindersSection);
    expect(reminders, findsOneWidget);
    final rect = tester.getRect(reminders);
    expect(rect.top, greaterThanOrEqualTo(0));
    expect(rect.top, lessThan(800));
    // Filtered to the category, with Add part for another one.
    expect(
      find.descendant(of: reminders, matching: find.text('Oil & Filter (1)')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: reminders, matching: find.text('Add part')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows each kind of reminder text', (tester) async {
    await pumpScreen(
      tester,
      car: testCar(),
      parts: [
        testPart('km', BuiltInCategories.brakes),
        testPart(
          'time',
          BuiltInCategories.suspension,
          intervalKm: null,
          intervalMonths: 12,
          lastChangeDate: DateTime(2026, 1, 1),
        ),
        testPart(
          'late',
          BuiltInCategories.electricalAc,
          intervalKm: null,
          intervalMonths: 3,
          lastChangeDate: DateTime(2026, 1, 1),
        ),
      ],
    );

    expect(inGrid('Due in about 53 days (3,000 km left)'), findsOneWidget);
    expect(inGrid('Due in 214 days (time limit)'), findsOneWidget);
    expect(inGrid('Due now (time limit passed)'), findsOneWidget);
  });

  testWidgets('no weekly km: "Y km left"', (tester) async {
    await pumpScreen(
      tester,
      car: testCar(weeklyKm: null),
      parts: [testPart('p1', BuiltInCategories.tyres)],
    );
    expect(inGrid('3,000 km left'), findsOneWidget);
  });

  testWidgets('no car: "Add your first car"', (tester) async {
    await pumpScreen(tester);
    expect(find.text('Add your first car'), findsOneWidget);
    expect(find.byType(CategoryCard), findsNothing);
  });

  final narrowParts = [
    testPart('red', BuiltInCategories.oilFilter, lastChange: 46000),
    testPart('orange', BuiltInCategories.tyres, lastChange: 47400),
    testPart('green', BuiltInCategories.brakes),
    testPart(
      'time',
      BuiltInCategories.suspension,
      intervalKm: null,
      intervalMonths: 12,
      lastChangeDate: DateTime(2026, 1, 1),
    ),
    testPart(
      'late',
      BuiltInCategories.electricalAc,
      intervalKm: null,
      intervalMonths: 3,
      lastChangeDate: DateTime(2026, 1, 1),
    ),
  ];
  const narrowCategories = [
    Category(id: 'c1', name: 'Automatic gearbox and transmission fluid'),
  ];

  for (final (name, theme) in [
    ('dark', AppTheme.dark),
    ('light', AppTheme.light),
  ]) {
    testWidgets('Arabic, $name, 320 wide: right to left, nothing overflows', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        car: testCar(),
        parts: narrowParts,
        categories: narrowCategories,
        language: 'ar',
        theme: theme,
        width: 320,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('حالة السيارة'), findsOneWidget);
      expect(inGrid('مستحق الآن (تجاوز 1,000 كم)'), findsOneWidget);
      // 214 takes the "many" form (it ends in 11-99).
      expect(inGrid('مستحق خلال 214 يومًا (حسب المدة)'), findsOneWidget);
      // The reminders section is there too, in Arabic.
      expect(find.text('التذكيرات'), findsOneWidget);
      expect(find.text('الكل (5)'), findsOneWidget);
      expect(
        find.descendant(
          of: cardOf('الإطارات'),
          matching: find.text('اقترب الموعد'),
        ),
        findsOneWidget,
      );
      expect(find.text('لا توجد قطع'), findsNWidgets(2));
      expect(
        Directionality.of(tester.element(find.byType(CategoryCard).first)),
        TextDirection.rtl,
      );
      // The first category of a row sits on the right in Arabic.
      expect(
        tester.getCenter(cardOf('الزيت والفلتر')).dx,
        greaterThan(tester.getCenter(cardOf('الإطارات')).dx),
      );
    });
  }

  testWidgets('English, 320 wide: nothing overflows', (tester) async {
    await pumpScreen(
      tester,
      car: testCar(),
      parts: narrowParts,
      categories: narrowCategories,
      width: 320,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic day plurals', (tester) async {
    // 1, 2, 5 and 20 days left on a 700 km/week car (100 km a day).
    await pumpScreen(
      tester,
      car: testCar(weeklyKm: 700),
      parts: [
        testPart(
          'd1',
          BuiltInCategories.oilFilter,
          intervalKm: 2100,
          lastChange: 50000,
        ),
        testPart(
          'd2',
          BuiltInCategories.tyres,
          intervalKm: 2200,
          lastChange: 50000,
        ),
        testPart(
          'd5',
          BuiltInCategories.brakes,
          intervalKm: 2500,
          lastChange: 50000,
        ),
        testPart(
          'd20',
          BuiltInCategories.motorService,
          intervalKm: 4000,
          lastChange: 50000,
        ),
      ],
      language: 'ar',
    );

    expect(inGrid('مستحق خلال يوم تقريبًا (متبقٍ 100 كم)'), findsOneWidget);
    expect(inGrid('مستحق خلال يومين تقريبًا (متبقٍ 200 كم)'), findsOneWidget);
    expect(inGrid('مستحق خلال 5 أيام تقريبًا (متبقٍ 500 كم)'), findsOneWidget);
    expect(
      inGrid('مستحق خلال 20 يومًا تقريبًا (متبقٍ 2,000 كم)'),
      findsOneWidget,
    );
  });
}
