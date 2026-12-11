import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/features/maintenance/controllers/part_details_controller.dart';

import '../fakes/in_memory_maintenance_data.dart';

import 'package:car_maintenance/features/maintenance/views/part_details_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_maintenance_repositories.dart';
import 'maintenance_test_app.dart';

void main() {
  late FakeMaintenanceRepositories repos;

  setUpAll(initializeDateFormatting);
  setUp(() => repos = FakeMaintenanceRepositories());

  /// Part details of [partId] among [parts], on testCar.
  Future<void> pumpDetails(
    WidgetTester tester, {
    String partId = 'p1',
    required List<Part> parts,
    String language = 'en',
    ThemeData? theme,
    double width = 412,
  }) async {
    await pumpMaintenanceApp(
      tester,
      home: const PartDetailsScreen(),
      providers: [
        ChangeNotifierProvider(
          create: (_) => PartDetailsController(
            partId: partId,
            selectedCar: repos,
            parts: repos,
            categories: repos,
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
    repos.emitParts('car1', parts);
    repos.emitCategories('car1', const []);
    await tester.pump();
  }

  /// The value shown on the row labelled [label].
  Finder valueOf(String label, String value) => find.descendant(
    of: find.ancestor(of: find.text(label), matching: find.byType(Row)),
    matching: find.text(value),
  );

  // Last change at 50,000 km on 1 Jan 2026, every 5,000 km, notify 10%.
  final oil = testPart('p1', BuiltInCategories.oilFilter);

  testWidgets('shows every value of the part', (tester) async {
    await pumpDetails(tester, parts: [oil]);

    // The large Android top bar draws the title twice (expanded, collapsed).
    expect(find.text('Part details'), findsWidgets);
    expect(find.text('Part p1'), findsOneWidget);
    expect(find.text('Due in about 53 days (3,000 km left)'), findsOneWidget);
    expect(find.text('Details'), findsOneWidget);
    expect(valueOf('Category', 'Oil & Filter'), findsOneWidget);
    expect(valueOf('Distance interval', '5,000 km'), findsOneWidget);
    expect(valueOf('Time interval', 'Not set'), findsOneWidget);
    expect(valueOf('Last change odometer', '50,000 km'), findsOneWidget);
    expect(valueOf('Last change date', 'Jan 1, 2026'), findsOneWidget);
    expect(valueOf('Remind me before', '10% of the interval'), findsOneWidget);
    expect(valueOf('Reminder at', '54,500 km'), findsOneWidget);
    expect(valueOf('Reminder date', 'Jul 15, 2026'), findsOneWidget);
    expect(valueOf('Due date', 'Jul 24, 2026'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Edit'), findsOneWidget);
  });

  testWidgets('a time-only part shows months and no km values', (tester) async {
    await pumpDetails(
      tester,
      parts: [
        testPart(
          'p1',
          BuiltInCategories.suspension,
          intervalKm: null,
          intervalMonths: 6,
        ),
      ],
    );
    expect(valueOf('Time interval', '6 months'), findsOneWidget);
    expect(valueOf('Distance interval', 'Not set'), findsOneWidget);
    expect(valueOf('Reminder at', 'Not set'), findsOneWidget);
    expect(valueOf('Due date', 'Jul 1, 2026'), findsOneWidget);
  });

  testWidgets('one month is singular', (tester) async {
    await pumpDetails(
      tester,
      parts: [
        testPart(
          'p1',
          BuiltInCategories.tyres,
          intervalMonths: 1,
          lastChangeDate: DateTime(2026, 5, 20),
        ),
      ],
    );
    expect(valueOf('Time interval', '1 month'), findsOneWidget);
  });

  testWidgets('a missing part says it no longer exists', (tester) async {
    await pumpDetails(tester, partId: 'gone', parts: [oil]);
    expect(find.text('This part no longer exists'), findsOneWidget);
    expect(find.text('Edit'), findsNothing);
  });

  for (final (name, theme) in [
    ('dark', AppTheme.dark),
    ('light', AppTheme.light),
  ]) {
    testWidgets('Arabic, $name, 320 wide: right to left, nothing overflows', (
      tester,
    ) async {
      await pumpDetails(
        tester,
        parts: [
          testPart(
            'p1',
            BuiltInCategories.electricalAc,
            intervalMonths: 12,
            lastChange: 46000,
          ),
        ],
        language: 'ar',
        theme: theme,
        width: 320,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('تفاصيل القطعة'), findsWidgets);
      expect(valueOf('الفاصل بالمسافة', '5,000 كم'), findsOneWidget);
      // 12 takes the "many" form.
      expect(valueOf('الفاصل الزمني', '12 شهرًا'), findsOneWidget);
      expect(find.text('مستحق الآن (تجاوز 1,000 كم)'), findsOneWidget);
      expect(find.text('تعديل'), findsOneWidget);
      // The label is at the start (right), the value at the end (left).
      expect(
        tester.getCenter(find.text('الفاصل بالمسافة')).dx,
        greaterThan(tester.getCenter(find.text('5,000 كم')).dx),
      );
    });
  }

  testWidgets('Arabic month forms', (tester) async {
    await pumpDetails(
      tester,
      parts: [
        testPart(
          'p1',
          BuiltInCategories.tyres,
          intervalMonths: 2,
          lastChangeDate: DateTime(2026, 5, 1),
        ),
      ],
      language: 'ar',
    );
    expect(valueOf('الفاصل الزمني', 'شهران'), findsOneWidget);
  });

  group('mark as changed', () {
    final markButton = find.widgetWithText(FilledButton, 'Mark as changed');

    testWidgets('sits above Edit and asks first; Cancel changes nothing', (
      tester,
    ) async {
      await pumpDetails(tester, parts: [oil]);
      expect(markButton, findsOneWidget);
      expect(
        tester.getTopLeft(markButton).dy,
        lessThan(
          tester.getTopLeft(find.widgetWithText(FilledButton, 'Edit')).dy,
        ),
      );

      await tester.tap(markButton);
      await tester.pumpAndSettle();
      expect(find.text('Mark Part p1 as changed?'), findsOneWidget);
      expect(
        find.text(
          'The last change becomes 52,000 km, today (Jun 1, 2026). '
          'No repair is added.',
        ),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(repos.markedChanged, isEmpty);
    });

    testWidgets('confirming marks the part and says so', (tester) async {
      await pumpDetails(tester, parts: [oil]);
      await tester.tap(markButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Mark as changed'));
      await tester.pumpAndSettle();

      expect(repos.markedChanged.single.$2.id, 'p1');
      expect(find.text('Marked as changed'), findsOneWidget);
      expect(repos.updatedParts, isEmpty);
    });

    testWidgets('a red part goes back to Not yet due with its full km', (
      tester,
    ) async {
      // In-memory data applies the change, like the real repository.
      final data = InMemoryMaintenanceData(
        car: testCar(),
        parts: [
          testPart(
            'p1',
            BuiltInCategories.oilFilter,
            lastChange: 46000,
          ).copyWith(name: 'Engine oil'),
        ],
        now: () => testToday,
      );
      await pumpMaintenanceApp(
        tester,
        home: const PartDetailsScreen(),
        providers: [
          ChangeNotifierProvider(
            create: (_) => PartDetailsController(
              partId: 'p1',
              selectedCar: data,
              parts: data,
              categories: data,
              now: () => testToday,
            ),
          ),
        ],
      );
      await tester.pumpAndSettle();
      expect(find.text('Due now (1,000 km over)'), findsOneWidget);

      await tester.tap(markButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Mark as changed'));
      await tester.pumpAndSettle();

      expect(find.text('Not yet due'), findsOneWidget);
      // 5,000 km at 400 km/week: 87.5 days, rounded up.
      expect(find.text('Due in about 88 days (5,000 km left)'), findsOneWidget);
      expect(valueOf('Last change odometer', '52,000 km'), findsOneWidget);
      expect(valueOf('Last change date', 'Jun 1, 2026'), findsOneWidget);
    });

    for (final (name, theme) in [
      ('dark', AppTheme.dark),
      ('light', AppTheme.light),
    ]) {
      testWidgets('Arabic, $name, 320 wide: the button and dialog fit', (
        tester,
      ) async {
        await pumpDetails(
          tester,
          parts: [oil.copyWith(name: 'زيت المحرك الاصطناعي بالكامل')],
          language: 'ar',
          theme: theme,
          width: 320,
        );
        await tester.tap(find.widgetWithText(FilledButton, 'تم التغيير'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(
          find.text('هل تم تغيير زيت المحرك الاصطناعي بالكامل؟'),
          findsOneWidget,
        );
        expect(
          find.text(
            'سيصبح آخر تغيير عند 52,000 كم، اليوم (1 يونيو 2026). '
            'لن يُضاف إصلاح.',
          ),
          findsOneWidget,
        );
        expect(find.widgetWithText(TextButton, 'إلغاء'), findsOneWidget);
      });
    }
  });
}
