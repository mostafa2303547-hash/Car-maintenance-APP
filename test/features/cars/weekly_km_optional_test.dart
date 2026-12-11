// Km per week is optional: many drivers do not know it. Without it the car
// is saved with weeklyKm null, reminders work on km alone (no predicted
// date) and every screen copes.
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/models/part_status.dart';
import 'package:car_maintenance/core/routes/app_routes.dart';
import 'package:car_maintenance/core/services/reminder_calculator.dart';
import 'package:car_maintenance/features/cars/car_form_validator.dart';
import 'package:car_maintenance/features/cars/controllers/car_form_controller.dart';
import 'package:car_maintenance/features/scan/controllers/odometer_validator.dart';
import 'package:car_maintenance/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_car_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  final now = DateTime(2026, 12, 10, 10);

  Car car({int? weeklyKm, int km = 52000}) => Car(
    id: 'c1',
    name: 'Corolla',
    currentOdometer: km,
    lastReadingDate: now,
    weeklyKm: weeklyKm,
    createdAt: DateTime(2026, 1, 1),
  );

  group('validation', () {
    test('an empty field is valid', () {
      expect(validateWeeklyKm(''), isNull);
      expect(validateWeeklyKm('   '), isNull);
      expect(parseKm(''), isNull);
    });

    test('a value is still checked when given', () {
      expect(validateWeeklyKm('400'), isNull);
      expect(validateWeeklyKm('abc'), carErrorWholeNumber);
      expect(validateWeeklyKm('5001'), carErrorWeeklyKmRange);
    });
  });

  group('CarFormController', () {
    test('adds a car with the field empty: weeklyKm is null', () {
      final cars = FakeCarRepository();
      final controller = CarFormController(cars, now: () => now);
      final id = controller.save(
        name: 'Corolla',
        odometer: '52,000',
        weeklyKm: '',
      );
      expect(id, isNotNull);
      expect(controller.weeklyKmError, isNull);
      expect(cars.cars.single.weeklyKm, isNull);
    });

    test('editing can clear a saved value', () {
      final cars = FakeCarRepository(cars: [car(weeklyKm: 400)]);
      final controller = CarFormController(cars, editing: cars.cars.single);
      controller.save(name: 'Corolla', odometer: '', weeklyKm: '');
      expect(cars.cars.single.weeklyKm, isNull);
    });

    test('leaving the empty field shows no error', () {
      final controller = CarFormController(FakeCarRepository());
      controller.checkWeeklyKm('');
      expect(controller.weeklyKmError, isNull);
    });
  });

  group('Firestore map', () {
    test('null is written and read back as null', () {
      final map = car().toMap();
      expect(map.containsKey('weeklyKm'), isTrue);
      expect(map['weeklyKm'], isNull);
      expect(Car.fromMap('c1', map).weeklyKm, isNull);
    });

    test('a missing field (older documents) reads as null', () {
      final map = car().toMap()..remove('weeklyKm');
      expect(Car.fromMap('c1', map).weeklyKm, isNull);
    });
  });

  group('reminders without km per week', () {
    final calculator = ReminderCalculator();
    Part oil({int lastKm = 50000, int? months}) => Part(
      id: 'oil',
      name: 'Engine oil',
      category: 'oilFilter',
      intervalKm: 5000,
      intervalMonths: months,
      lastChangeOdometer: lastKm,
      lastChangeDate: now.subtract(const Duration(days: 30)),
    );

    for (final weeklyKm in [null, 0]) {
      test('weeklyKm $weeklyKm: km checks only, no predicted date', () {
        final r = calculator.forPart(
          oil(),
          car(weeklyKm: weeklyKm),
          today: now,
        );
        expect(r.status, PartStatus.notYetDue);
        expect(r.kmLeft, 3000);
        expect(r.kmDueDate, isNull);
        expect(r.kmNotifyDate, isNull);
        expect(r.dueDate, isNull);
        expect(r.textKind, ReminderTextKind.kmOnlyNoWeeklyKm);
        expect(r.usedPercent, closeTo(40, 0.001));
      });
    }

    test('still turns Approaching and Due by km', () {
      expect(
        calculator.forPart(oil(), car(km: 54600), today: now).status,
        PartStatus.approaching,
      );
      expect(
        calculator.forPart(oil(), car(km: 55100), today: now).status,
        PartStatus.due,
      );
    });

    test('a time interval still gives a date', () {
      final r = calculator.forPart(oil(months: 6), car(), today: now);
      expect(r.timeDueDate, isNotNull);
      expect(r.dueDate, r.timeDueDate);
    });
  });

  test('odometer check uses the 500 km allowance alone', () {
    expect(
      OdometerValidator.validate(
        currentOdometer: 52000,
        newReading: 52500,
        weeklyKm: null,
        lastReadingDate: now,
        now: now,
      ),
      OdometerValidation.valid,
    );
    expect(
      OdometerValidator.validate(
        currentOdometer: 52000,
        newReading: 52501,
        weeklyKm: null,
        lastReadingDate: now,
        now: now,
      ),
      OdometerValidation.warning,
    );
  });

  group('Add car form', () {
    for (final language in ['en', 'ar']) {
      testWidgets('says the field is optional and saves it empty ($language)', (
        tester,
      ) async {
        final l10n = lookupAppLocalizations(Locale(language));
        final app = await pumpApp(
          tester,
          initialRoute: AppRoutes.carList,
          language: language,
        );
        await tester.tap(find.byTooltip(l10n.addCar));
        await tester.pumpAndSettle();

        expect(find.text(l10n.fieldWeeklyKm), findsOneWidget);
        expect(
          l10n.fieldWeeklyKm,
          language == 'en' ? contains('optional') : contains('اختياري'),
        );

        final fields = find.byType(TextField);
        await tester.enterText(fields.at(0), 'Corolla');
        await tester.enterText(fields.at(1), '52000');
        await tester.tap(find.widgetWithText(FilledButton, l10n.saveCarButton));
        await tester.pumpAndSettle();

        expect(app.repositories.cars.cars, hasLength(1));
        expect(app.repositories.cars.cars.single.weeklyKm, isNull);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
