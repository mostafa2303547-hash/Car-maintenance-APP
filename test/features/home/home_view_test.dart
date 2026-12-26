import 'package:car_maintenance/core/models/part_status.dart';
import 'package:car_maintenance/core/models/repair.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/features/cars/views/car_form_view.dart';
import 'package:car_maintenance/features/home/controllers/reminder_source.dart';
import 'package:car_maintenance/features/home/views/home_view.dart';
import 'package:car_maintenance/features/scan/views/scan_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_odometer_scanner.dart';
import '../../fakes/fake_reminder_source.dart';
import '../../helpers/pump_app.dart';

const _reminders = [
  UpcomingReminder(
    partId: 'p1',
    partName: 'Engine oil',
    category: 'oilFilter',
    status: PartStatus.due,
    reason: ReminderReason.km,
    kmLeft: -200,
  ),
  UpcomingReminder(
    partId: 'p2',
    partName: 'Front tyres',
    category: 'tyres',
    status: PartStatus.approaching,
    reason: ReminderReason.time,
    daysLeft: 20,
  ),
  UpcomingReminder(
    partId: 'p3',
    partName: 'Brake pads',
    category: 'brakes',
    status: PartStatus.notYetDue,
    reason: ReminderReason.km,
    kmLeft: 3000,
    daysLeft: 53,
  ),
  UpcomingReminder(
    partId: 'p4',
    partName: 'Air filter',
    category: 'motorService',
    status: PartStatus.notYetDue,
    reason: ReminderReason.km,
    kmLeft: 9000,
    daysLeft: 158,
  ),
];

void main() {
  Future<TestApp> pumpHome(
    WidgetTester tester, {
    String language = 'en',
    TargetPlatform platform = TargetPlatform.android,
    ThemeData? theme,
    bool withCar = true,
    List<UpcomingReminder> reminders = _reminders,
    double textScale = 1,
  }) async {
    final app = await pumpApp(
      tester,
      initialRoute: '/home',
      extraRoutes: {
        '/home': (_) => const HomeView(),
        AppRoutes.scan: (_) => ScanView(scanner: FakeOdometerScanner()),
      },
      language: language,
      platform: platform,
      theme: theme,
      textScale: textScale,
      cars: withCar ? [testCar('c1', name: 'Toyota Corolla')] : const [],
      reminders: FakeReminderSource({'c1': reminders}),
    );
    return app;
  }

  testWidgets('shows the car, odometer, top 3 reminders and last repair', (
    tester,
  ) async {
    final app = await pumpHome(tester);
    app.repositories.repairs.addRepair(
      'c1',
      Repair(
        id: '',
        title: 'Brake pads',
        category: 'brakes',
        date: DateTime(2026, 11, 12),
        odometer: 51900,
        costEgp: 1250,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Toyota Corolla'), findsWidgets);
    expect(find.text('400 km a week'), findsOneWidget);
    expect(find.text('52,340 km'), findsOneWidget);
    // Read on 7 Dec 2026, so always over 7 days old: the estimate shows.
    expect(find.textContaining('km now (estimated)'), findsOneWidget);
    expect(find.text('Due now (200 km over)'), findsOneWidget);
    expect(find.text('Due in 20 days (time limit)'), findsOneWidget);
    expect(find.text('Due in about 53 days (3,000 km left)'), findsOneWidget);
    // Only the 3 most urgent.
    expect(find.text('Air filter'), findsNothing);

    await tester.scrollUntilVisible(find.text('1,250 EGP'), 200);
    expect(find.text('Nov 12, 2026 · 51,900 km'), findsOneWidget);
    // Android: the scan button floats.
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty reminders and repairs say so', (tester) async {
    await pumpHome(tester, reminders: const []);
    expect(find.text('No reminders yet'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('No repairs yet'), 200);
    expect(find.text('No repairs yet'), findsOneWidget);
  });

  testWidgets('with no cars it offers to add one', (tester) async {
    await pumpHome(tester, withCar: false);
    expect(find.text('Add your first car'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, 'Add car'));
    await tester.pumpAndSettle();
    expect(find.byType(CarFormView), findsOneWidget);
  });

  testWidgets('the swap icon opens the car switcher', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.byTooltip('Switch car'));
    await tester.pumpAndSettle();
    expect(find.text('Edit cars'), findsOneWidget);
  });

  testWidgets('iOS: scan sits in the card and opens Scan odometer', (
    tester,
  ) async {
    await pumpHome(tester, platform: TargetPlatform.iOS);
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.text('Scan odometer'));
    await tester.pumpAndSettle();
    expect(find.byType(ScanView), findsOneWidget);
    expect(find.text('52,340 km'), findsOneWidget);
  });

  testWidgets('Android: the floating button opens Scan odometer', (
    tester,
  ) async {
    await pumpHome(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(ScanView), findsOneWidget);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('Arabic, light, 200% text on ${platform.name}: no overflow', (
      tester,
    ) async {
      await pumpHome(
        tester,
        language: 'ar',
        platform: platform,
        theme: AppTheme.light,
        textScale: 2,
      );
      expect(find.text('العدّاد'), findsOneWidget);
      expect(find.textContaining('كم الآن (تقديري)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('مستحق الآن (تجاوز 200 كم)'),
        200,
      );
      expect(find.text('القادم'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('آخر إصلاح'), 200);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the Scan button opens Scan once, even on a double tap', (
    tester,
  ) async {
    await pumpHome(tester);
    final scan = find.text('Scan odometer');
    await tester.tap(scan);
    await tester.tap(scan, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byType(ScanView), findsOneWidget);

    // Back on Home, Scan opens again.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ScanView), findsNothing);
    await tester.tap(find.text('Scan odometer'));
    await tester.pumpAndSettle();
    expect(find.byType(ScanView), findsOneWidget);
  });

  for (final weeklyKm in [null, 0]) {
    testWidgets('km per week $weeklyKm: no "km a week" line, reminders show', (
      tester,
    ) async {
      await pumpApp(
        tester,
        initialRoute: '/home',
        extraRoutes: {'/home': (_) => const HomeView()},
        cars: [testCar('c1', name: 'Toyota Corolla', weeklyKm: weeklyKm)],
        reminders: FakeReminderSource({'c1': _reminders}),
      );
      expect(find.textContaining('km a week'), findsNothing);
      expect(find.textContaining('(estimated)'), findsNothing);
      expect(find.text('Engine oil'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
