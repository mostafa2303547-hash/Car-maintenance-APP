// Integration tests across the three pieces of module 2 and its neighbours:
// Eyad's cars, Home and car switcher, Pola's odometer scan and reminder
// scheduler, and Sherif's maintenance tab and ReminderCalculator. They run
// the app's real routes, views, controllers and calculator over in-memory
// repositories (no Firebase, no camera), from the bottom bar onwards.
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/services/reminder_scheduler.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/features/maintenance/widgets/reminder_tile.dart';
import 'package:car_maintenance/features/scan/views/confirm_reading_view.dart';
import 'package:car_maintenance/features/scan/views/scan_view.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_odometer_scanner.dart';
import '../helpers/pump_app.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _ar = lookupAppLocalizations(const Locale('ar'));

/// Engine oil every 5,000 km, last changed at [lastKm].
Part _oil({int lastKm = 50000, String id = 'oil'}) => Part(
  id: id,
  name: 'Engine oil',
  category: 'oilFilter',
  intervalKm: 5000,
  lastChangeOdometer: lastKm,
  lastChangeDate: DateTime.now().subtract(const Duration(days: 1)),
);

/// A car last read today, so day counts start from today.
Car _car(String id, {String? name, int km = 50000}) =>
    testCar(id, name: name, km: km).copyWith(lastReadingDate: DateTime.now());

void main() {
  late FakeOdometerScanner scanner;

  setUp(() => scanner = FakeOdometerScanner());

  Future<TestApp> pumpShell(
    WidgetTester tester, {
    List<Car> cars = const [],
    List<(String, Part)> parts = const [],
    String language = 'en',
    TargetPlatform platform = TargetPlatform.android,
    ThemeData? theme,
  }) {
    return pumpApp(
      tester,
      initialRoute: AppRoutes.main,
      cars: cars,
      parts: parts,
      language: language,
      platform: platform,
      theme: theme,
      size: const Size(390, 844),
      extraRoutes: {AppRoutes.scan: (_) => ScanView(scanner: scanner)},
    );
  }

  /// The screen's vertical list (not a row of chips).
  Finder vertical() => find
      .byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      )
      .first;

  /// Lets an Android toast go by itself (about 4 seconds).
  Future<void> waitForToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  Future<void> openScan(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
    expect(find.byType(ScanView), findsOneWidget);
  }

  Future<void> typeReading(
    WidgetTester tester,
    String manualLabel,
    String saveLabel,
    String value,
  ) async {
    await tester.tap(find.text(manualLabel));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), value);
    await tester.tap(find.text(saveLabel));
    await tester.pumpAndSettle();
  }

  testWidgets('add a car, add a part, scan: Home and Maintenance follow', (
    tester,
  ) async {
    final app = await pumpShell(tester);

    // Eyad: add the first car from Home.
    expect(find.text(_en.emptyCarTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, _en.addCar));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Toyota Corolla');
    await tester.enterText(fields.at(1), '50000');
    await tester.enterText(fields.at(2), '400');
    await tester.tap(find.text(_en.saveCarButton));
    await tester.pumpAndSettle();

    expect(find.text('Toyota Corolla'), findsWidgets);
    expect(find.text('50,000 km'), findsOneWidget);
    expect(find.text(_en.noRemindersTitle), findsOneWidget);
    await waitForToast(tester);

    // Sherif: a part on the new car (the form has its own tests).
    final carId = app.repositories.cars.cars.single.id;
    app.repositories.maintenance.seed(carId, parts: [_oil()]);
    await tester.pumpAndSettle();

    // 5,000 km at 400 km a week: about 88 days.
    expect(find.text('Engine oil'), findsOneWidget);
    expect(find.text(_en.reminderDueInDaysKm(88, '5,000')), findsOneWidget);
    expect(find.text(_en.statusNotYetDue), findsWidgets);

    // Pola: type a reading that is much higher than expected.
    await openScan(tester, _en.scanOdometer);
    expect(find.text('50,000 km'), findsOneWidget);
    await typeReading(tester, _en.typeManually, _en.saveReadingButton, '54600');
    expect(find.text(_en.readingWarningTitle), findsOneWidget);
    await tester.tap(find.text(_en.saveAnyway));
    await tester.pumpAndSettle();

    // Back on Home: the new km, the toast, and Sherif's calculator turns
    // the oil orange with 400 km left (7 days).
    expect(find.byType(ScanView), findsNothing);
    expect(find.text(_en.readingSaved), findsOneWidget);
    expect(find.text('54,600 km'), findsOneWidget);
    expect(find.text(_en.reminderDueInDaysKm(7, '400')), findsOneWidget);
    expect(find.text(_en.statusApproaching), findsWidgets);

    final car = app.repositories.cars.cars.single;
    expect(car.currentOdometer, 54600);
    expect(app.repositories.cars.readings[carId]!.map((r) => r.value), [
      50000,
      54600,
    ]);

    // Sherif's Maintenance tab shows the same status.
    await tester.tap(find.text(_en.navMaintenance));
    await tester.pumpAndSettle();
    expect(find.text(_en.categoryOilFilter), findsWidgets);
    expect(find.text(_en.statusApproaching), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a reading lower than the car is refused and changes nothing', (
    tester,
  ) async {
    final app = await pumpShell(
      tester,
      cars: [_car('c1', name: 'Toyota Corolla', km: 52000)],
      parts: [('c1', _oil())],
    );
    final before = find.text(_en.reminderDueInDaysKm(53, '3,000'));
    expect(before, findsOneWidget);

    await openScan(tester, _en.scanOdometer);
    await typeReading(tester, _en.typeManually, _en.saveReadingButton, '51000');

    expect(find.byType(ConfirmReadingView), findsOneWidget);
    expect(find.text(_en.readingLowerThan('52,000')), findsOneWidget);
    expect(app.repositories.cars.cars.single.currentOdometer, 52000);

    // Back to Home without saving: still the same reminder.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(before, findsOneWidget);
    expect(find.text(_en.readingSaved), findsNothing);
  });

  testWidgets('the scheduler follows a scanned reading (Pola + Sherif)', (
    tester,
  ) async {
    final app = await pumpShell(
      tester,
      cars: [_car('c1', km: 52000)],
      parts: [('c1', _oil())],
    );

    List<ReminderCandidate> candidates() =>
        ReminderScheduler.buildCandidates(app.repositories.cars.cars, {
          'c1': [_oil()],
        }, now: DateTime.now());

    // 3,000 km left: a notify day and a due day are both ahead.
    expect(candidates(), hasLength(2));
    final dueBefore = candidates().singleWhere((c) => c.isDueDate).date;

    scanner.number = '54800';
    await openScan(tester, _en.scanOdometer);
    await tester.tap(find.text(_en.takePhoto));
    await tester.pumpAndSettle();
    expect(find.text('54,800'), findsOneWidget);
    await tester.tap(find.text(_en.saveReadingButton));
    await tester.pumpAndSettle();
    // 2,800 km in a day is more than expected: it asks first.
    await tester.tap(find.text(_en.saveAnyway));
    await tester.pumpAndSettle();

    expect(app.repositories.cars.readings['c1']!.last.value, 54800);
    // The notify day is now past: the heads-up is shown right away and only
    // the (earlier) due day is still scheduled.
    final after = candidates();
    final late = after.where((c) => c.isLate).single;
    expect(late.isDueDate, isFalse);
    final scheduled = ReminderScheduler.keepNearest(after, now: DateTime.now());
    expect(scheduled.single.isDueDate, isTrue);
    expect(scheduled.single.date.isBefore(dueBefore), isTrue);
  });

  testWidgets('switching car makes Scan update the car on screen', (
    tester,
  ) async {
    final app = await pumpShell(
      tester,
      cars: [
        _car('c1', name: 'Toyota Corolla', km: 52000),
        _car('c2', name: 'Kia Picanto', km: 30000),
      ],
    );
    expect(find.text('Toyota Corolla'), findsWidgets);

    // Eyad's car switcher.
    await tester.tap(find.byTooltip(_en.switchCarTooltip));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kia Picanto').last);
    await tester.pumpAndSettle();
    expect(find.text('30,000 km'), findsOneWidget);

    await openScan(tester, _en.scanOdometer);
    expect(find.text('Kia Picanto'), findsOneWidget);
    await typeReading(tester, _en.typeManually, _en.saveReadingButton, '30100');

    expect(find.text('30,100 km'), findsOneWidget);
    final cars = {for (final c in app.repositories.cars.cars) c.id: c};
    expect(cars['c2']!.currentOdometer, 30100);
    expect(cars['c1']!.currentOdometer, 52000);
  });

  testWidgets('Mark as changed after a scan turns the oil green again', (
    tester,
  ) async {
    await pumpShell(
      tester,
      cars: [_car('c1', km: 50000)],
      parts: [('c1', _oil())],
    );

    await openScan(tester, _en.scanOdometer);
    await typeReading(tester, _en.typeManually, _en.saveReadingButton, '55200');
    await tester.tap(find.text(_en.saveAnyway));
    await tester.pumpAndSettle();
    expect(find.text(_en.reminderDueNowKm('200')), findsOneWidget);
    await waitForToast(tester);

    // Sherif: Maintenance > the reminder > Mark as changed.
    await tester.tap(find.text(_en.navMaintenance));
    await tester.pumpAndSettle();
    final tile = find.ancestor(
      of: find.text('Engine oil'),
      matching: find.byType(ReminderTile),
    );
    await tester.scrollUntilVisible(tile, 200, scrollable: vertical());
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    final mark = find.widgetWithText(FilledButton, _en.markChangedButton);
    await tester.scrollUntilVisible(mark, 200, scrollable: vertical());
    await tester.tap(mark);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, _en.markChangedButton));
    await tester.pumpAndSettle();
    expect(find.text(_en.markedChangedMessage), findsOneWidget);

    // Home: a full 5,000 km from the scanned reading.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.navHome));
    await tester.pumpAndSettle();
    expect(find.text('55,200 km'), findsOneWidget);
    expect(find.text(_en.reminderDueInDaysKm(88, '5,000')), findsOneWidget);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('Arabic, light, ${platform.name}: scan to a due reminder', (
      tester,
    ) async {
      scanner.number = '55200';
      final app = await pumpShell(
        tester,
        cars: [_car('c1', name: 'تويوتا كورولا', km: 50000)],
        parts: [('c1', _oil())],
        language: 'ar',
        platform: platform,
        theme: AppTheme.light,
      );

      await openScan(tester, _ar.scanOdometer);
      await tester.tap(find.text(_ar.takePhoto));
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmReadingView), findsOneWidget);
      await tester.tap(find.text(_ar.saveReadingButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_ar.saveAnyway));
      await tester.pumpAndSettle();

      expect(app.repositories.cars.cars.single.currentOdometer, 55200);
      expect(find.text(_ar.reminderDueNowKm('200')), findsOneWidget);
      expect(find.text(_ar.statusDue), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
