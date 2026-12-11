import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/theme/app_theme.dart';
import 'package:car_maintenance/core/widgets/adaptive/adaptive.dart';
import 'package:car_maintenance/features/cars/views/car_form_view.dart';
import 'package:car_maintenance/features/cars/widgets/car_switcher_sheet.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final language in ['en', 'ar']) {
      testWidgets('Add car renders on ${platform.name} in $language', (
        tester,
      ) async {
        await pumpApp(
          tester,
          initialRoute: AppRoutes.carForm,
          language: language,
          platform: platform,
          theme: language == 'ar' ? AppTheme.light : null,
        );
        expect(
          find.text(language == 'en' ? 'Add car' : 'إضافة سيارة'),
          findsWidgets,
        );
        expect(
          find.text(language == 'en' ? 'Save car' : 'حفظ السيارة'),
          findsOneWidget,
        );
        expect(find.byType(TextField), findsNWidgets(3));
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Add car fits at 200% text in Arabic on iOS', (tester) async {
    await pumpApp(
      tester,
      initialRoute: AppRoutes.carForm,
      language: 'ar',
      platform: TargetPlatform.iOS,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('adding a car saves it, selects it and shows the toast', (
    tester,
  ) async {
    final app = await pumpApp(
      tester,
      initialRoute: AppRoutes.carList,
      cars: [testCar('c1', name: 'Corolla')],
    );
    await tester.tap(find.byTooltip('Add car'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Elantra');
    await tester.enterText(fields.at(1), '18,900');
    await tester.tap(find.widgetWithText(FilledButton, 'Save car'));
    await tester.pumpAndSettle();
    expect(app.repositories.cars.cars.last.name, 'Elantra');
    expect(app.repositories.cars.cars.last.currentOdometer, 18900);
    expect(find.text('Car saved'), findsOneWidget);
    // Back on My cars, the new car is selected.
    expect(find.text('Elantra'), findsOneWidget);
    expect(app.repositories.users.user!.selectedCarId, 'car-0');
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final language in ['en', 'ar']) {
      testWidgets('a double tap on Save adds one car and closes only the form '
          '(${platform.name}, $language)', (tester) async {
        final app = await pumpApp(
          tester,
          initialRoute: AppRoutes.carList,
          platform: platform,
          language: language,
          cars: [testCar('c1', name: 'Corolla')],
        );
        final l10n = lookupAppLocalizations(Locale(language));
        await tester.tap(find.byTooltip(l10n.addCar));
        await tester.pumpAndSettle();
        expect(find.byType(CarFormView), findsOneWidget);
        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'Elantra');
        await tester.enterText(fields.at(1), '18900');
        final save = find.text(l10n.saveCarButton);
        await tester.tap(save);
        await tester.tap(save, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.byType(CarFormView), findsNothing);
        expect(app.repositories.cars.cars, hasLength(2));
        // Still on My cars, with the new car.
        expect(find.text('Elantra'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      });
    }
  }

  testWidgets('invalid fields show their errors and save nothing', (
    tester,
  ) async {
    final app = await pumpApp(tester, initialRoute: AppRoutes.carForm);
    await tester.enterText(find.byType(TextField).at(1), '12.5');
    await tester.enterText(find.byType(TextField).at(2), '9000');
    await tester.tap(find.widgetWithText(FilledButton, 'Save car'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required.'), findsOneWidget);
    expect(find.text('Enter a whole number of km.'), findsOneWidget);
    expect(find.text('Enter 0 to 5,000 km.'), findsOneWidget);
    expect(app.repositories.cars.cars, isEmpty);
  });

  testWidgets('editing shows the odometer read-only', (tester) async {
    final car = testCar('c1', name: 'Corolla');
    final app = await pumpApp(
      tester,
      initialRoute: AppRoutes.carForm,
      arguments: CarFormArgs(car: car),
      cars: [car],
    );
    expect(find.text('Edit car'), findsOneWidget);
    expect(find.text('52,340'), findsOneWidget);
    final odometer = tester.widget<TextField>(find.byType(TextField).at(1));
    expect(odometer.readOnly, isTrue);
    expect(find.text('Changes only when you save a new reading.'), findsOne);
    await tester.enterText(find.byType(TextField).at(0), 'Corolla 2019');
    await tester.tap(find.widgetWithText(FilledButton, 'Save car'));
    await tester.pumpAndSettle();
    expect(app.repositories.cars.cars.single.name, 'Corolla 2019');
    expect(app.repositories.cars.cars.single.currentOdometer, 52340);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('deleting a car asks first (${platform.name})', (tester) async {
      final app = await pumpApp(
        tester,
        initialRoute: AppRoutes.carList,
        platform: platform,
        cars: [
          testCar('c1', name: 'Corolla'),
          testCar('c2', name: 'Elantra'),
        ],
      );
      expect(find.text('My cars'), findsWidgets);
      await tester.tap(find.byTooltip('Delete car').last);
      await tester.pumpAndSettle();
      expect(find.text('Delete Elantra?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(app.repositories.cars.cars, hasLength(2));

      await tester.tap(find.byTooltip('Delete car').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(app.repositories.cars.cars.map((c) => c.name), ['Corolla']);
      expect(find.text('Elantra'), findsNothing);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    });
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final language in ['en', 'ar']) {
      testWidgets('the switcher selects a car (${platform.name}, $language)', (
        tester,
      ) async {
        final app = await pumpApp(
          tester,
          initialRoute: AppRoutes.carList,
          platform: platform,
          language: language,
          cars: [
            testCar('c1', name: 'Corolla'),
            testCar('c2', name: 'Elantra'),
          ],
        );
        final context = tester.element(find.byType(AppPage));
        showCarSwitcher(context);
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Elantra').last);
        await tester.pumpAndSettle();
        expect(app.repositories.users.user!.selectedCarId, 'c2');
      });
    }
  }
}
