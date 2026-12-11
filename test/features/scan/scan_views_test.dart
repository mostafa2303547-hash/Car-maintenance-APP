import 'package:car_maintenance/core/controllers/selected_car_controller.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/features/scan/controllers/odometer_scanner.dart';
import 'package:car_maintenance/features/scan/views/confirm_reading_view.dart';
import 'package:car_maintenance/features/scan/views/scan_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../fakes/fake_odometer_scanner.dart';
import '../../helpers/pump_app.dart';

void main() {
  Future<TestApp> pumpScan(
    WidgetTester tester,
    FakeOdometerScanner scanner, {
    String language = 'en',
    TargetPlatform platform = TargetPlatform.android,
    ThemeData? theme,
    double textScale = 1,
  }) {
    // A start page under Scan, so Scan can pop back to it.
    return pumpApp(
      tester,
      initialRoute: '/start',
      language: language,
      platform: platform,
      theme: theme,
      textScale: textScale,
      cars: [testCar('c1', name: 'Toyota Corolla', weeklyKm: 400)],
      extraRoutes: {
        // Like Home, the start page watches the selected car.
        '/start': (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.scan),
              child: Text(
                'open',
                semanticsLabel: context
                    .watch<SelectedCarController>()
                    .selectedCar
                    ?.name,
              ),
            ),
          ),
        ),
        AppRoutes.scan: (_) => ScanView(scanner: scanner),
      },
    );
  }

  Future<void> openScan(WidgetTester tester) async {
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the car and its odometer, with three ways in', (
    tester,
  ) async {
    await pumpScan(tester, FakeOdometerScanner());
    await openScan(tester);

    expect(find.text('Scan odometer'), findsOneWidget);
    expect(find.text('52,340 km'), findsOneWidget);
    expect(find.text('Toyota Corolla'), findsOneWidget);
    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
    expect(find.text('Type it manually'), findsOneWidget);
  });

  testWidgets('a photo opens the confirm screen with the number read', (
    tester,
  ) async {
    final scanner = FakeOdometerScanner(number: '52900');
    final app = await pumpScan(tester, scanner);
    await openScan(tester);

    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();

    expect(find.byType(ConfirmReadingView), findsOneWidget);
    expect(find.text('Confirm odometer reading'), findsOneWidget);
    expect(find.widgetWithText(TextField, '52,900'), findsOneWidget);
    expect(find.text('Current: 52,340 km'), findsOneWidget);

    await tester.tap(find.text('Save reading'));
    await tester.pumpAndSettle();

    // Back past Scan to the screen that opened it.
    expect(find.text('open'), findsOneWidget);
    expect(app.repositories.cars.cars.single.currentOdometer, 52900);
    expect(app.repositories.cars.readings['c1']!.last.value, 52900);
  });

  testWidgets('no number found: the confirm screen says so, field empty', (
    tester,
  ) async {
    await pumpScan(tester, FakeOdometerScanner());
    await openScan(tester);

    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('could not detect the odometer number'),
      findsOneWidget,
    );
    expect(find.byType(ConfirmReadingView), findsOneWidget);
  });

  testWidgets('a lower reading is refused under the field', (tester) async {
    final app = await pumpScan(tester, FakeOdometerScanner());
    await openScan(tester);
    await tester.tap(find.text('Type it manually'));
    await tester.pumpAndSettle();

    expect(find.text('Enter reading'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '50000');
    await tester.tap(find.text('Save reading'));
    await tester.pumpAndSettle();

    expect(
      find.text("Can't be lower than the current reading (52,340 km)."),
      findsOneWidget,
    );
    expect(find.byType(ConfirmReadingView), findsOneWidget);
    expect(app.repositories.cars.cars.single.currentOdometer, 52340);
  });

  testWidgets('a much higher reading asks first; Cancel keeps the screen', (
    tester,
  ) async {
    final app = await pumpScan(tester, FakeOdometerScanner());
    await openScan(tester);
    await tester.tap(find.text('Type it manually'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '90000');
    await tester.tap(find.text('Save reading'));
    await tester.pumpAndSettle();
    expect(find.text('Check this reading'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmReadingView), findsOneWidget);
    expect(app.repositories.cars.cars.single.currentOdometer, 52340);

    await tester.tap(find.text('Save reading'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save anyway'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(app.repositories.cars.cars.single.currentOdometer, 90000);
  });

  testWidgets('camera blocked: a banner and Open settings', (tester) async {
    final scanner = FakeOdometerScanner(access: CameraAccess.blocked);
    await pumpScan(tester, scanner);
    await openScan(tester);

    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Camera permission was denied'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    expect(scanner.settingsOpened, 1);
    expect(find.byType(ConfirmReadingView), findsNothing);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('Arabic, light, 200% text on ${platform.name}: no overflow', (
      tester,
    ) async {
      await pumpScan(
        tester,
        FakeOdometerScanner(number: '52900'),
        language: 'ar',
        platform: platform,
        theme: AppTheme.light,
        textScale: 2,
      );
      await openScan(tester);
      expect(find.text('مسح العدّاد'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('التقاط صورة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('التقاط صورة'));
      await tester.pumpAndSettle();
      expect(find.byType(ConfirmReadingView), findsOneWidget);
      expect(find.text('حفظ القراءة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a photo Android kept after closing the app opens to confirm', (
    tester,
  ) async {
    final scanner = FakeOdometerScanner(number: '52900')
      ..lost = '/fake/lost.jpg';
    await pumpScan(tester, scanner);
    await openScan(tester);

    expect(find.byType(ConfirmReadingView), findsOneWidget);
    expect(find.widgetWithText(TextField, '52,900'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failing reader still opens the confirm screen', (
    tester,
  ) async {
    final scanner = FakeOdometerScanner(number: '52900')..readFails = true;
    await pumpScan(tester, scanner);
    await openScan(tester);

    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmReadingView), findsOneWidget);
    expect(
      find.textContaining('could not detect the odometer number'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Android back from confirm returns to Scan, then out', (
    tester,
  ) async {
    await pumpScan(tester, FakeOdometerScanner(number: '52900'));
    await openScan(tester);
    await tester.tap(find.text('Take photo'));
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmReadingView), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmReadingView), findsNothing);
    expect(find.byType(ScanView), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });
}
