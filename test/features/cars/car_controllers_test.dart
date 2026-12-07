import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/odometer_reading.dart';
import 'package:car_maintenance/features/cars/car_form_validator.dart';
import 'package:car_maintenance/features/cars/controllers/car_form_controller.dart';
import 'package:car_maintenance/features/cars/controllers/car_list_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_car_repository.dart';

void main() {
  final now = DateTime(2026, 12, 7, 10);
  final corolla = Car(
    id: 'c1',
    name: 'Corolla',
    currentOdometer: 52340,
    lastReadingDate: DateTime(2026, 12, 1),
    weeklyKm: 400,
    createdAt: DateTime(2026, 1, 1),
  );

  group('CarFormController adding', () {
    late FakeCarRepository cars;
    late CarFormController controller;

    setUp(() {
      cars = FakeCarRepository();
      controller = CarFormController(cars, now: () => now);
    });

    test('saves the car and its odometer as the first manual reading', () {
      final id = controller.save(
        name: ' Toyota Corolla 2019 ',
        odometer: '52,340',
        weeklyKm: '400',
      );
      expect(id, isNotNull);
      final saved = cars.cars.single;
      expect(saved.id, id);
      expect(saved.name, 'Toyota Corolla 2019');
      expect(saved.currentOdometer, 52340);
      expect(saved.weeklyKm, 400);
      expect(saved.lastReadingDate, now);
      expect(saved.createdAt, now);
      final reading = cars.readings[id]!.single;
      expect(reading.value, 52340);
      expect(reading.source, ReadingSource.manual);
    });

    test('weekly km is optional', () {
      controller.save(name: 'Car', odometer: '0', weeklyKm: '');
      expect(cars.cars.single.weeklyKm, isNull);
    });

    test('invalid fields save nothing and show errors', () {
      final id = controller.save(name: '', odometer: '1.5', weeklyKm: '9000');
      expect(id, isNull);
      expect(controller.nameError, carErrorRequired);
      expect(controller.odometerError, carErrorWholeNumber);
      expect(controller.weeklyKmError, carErrorWeeklyKmRange);
      expect(cars.cars, isEmpty);
    });

    test('leaving a field checks it; an untouched empty one stays quiet', () {
      controller.checkName('');
      controller.checkOdometer('');
      expect(controller.nameError, isNull);
      expect(controller.odometerError, isNull);
      controller.checkOdometer('2,000,000');
      expect(controller.odometerError, carErrorOdometerRange);
      controller.checkOdometer('');
      expect(controller.odometerError, carErrorRequired);
      controller.checkWeeklyKm('abc');
      expect(controller.weeklyKmError, carErrorWholeNumber);
    });
  });

  group('CarFormController editing', () {
    late FakeCarRepository cars;
    late CarFormController controller;

    setUp(() {
      cars = FakeCarRepository(cars: [corolla]);
      controller = CarFormController(cars, editing: corolla, now: () => now);
    });

    test('changes the name and weekly km only, never the odometer', () {
      expect(controller.isEditing, isTrue);
      final id = controller.save(
        name: 'Corolla 2019',
        odometer: '1',
        weeklyKm: '',
      );
      expect(id, 'c1');
      final saved = cars.cars.single;
      expect(saved.name, 'Corolla 2019');
      expect(saved.weeklyKm, isNull);
      expect(saved.currentOdometer, 52340);
      expect(saved.lastReadingDate, DateTime(2026, 12, 1));
    });

    test('the read-only odometer is not validated', () {
      expect(
        controller.save(name: 'Corolla', odometer: '', weeklyKm: '400'),
        'c1',
      );
      expect(controller.odometerError, isNull);
    });
  });

  group('CarListController', () {
    test('deletes a car', () async {
      final cars = FakeCarRepository(cars: [corolla]);
      final controller = CarListController(cars);
      expect(await controller.delete('c1'), isTrue);
      expect(cars.cars, isEmpty);
      expect(controller.deletingId, isNull);
      expect(controller.failed, isFalse);
    });

    test('reports a failed delete', () async {
      final controller = CarListController(_FailingCarRepository());
      expect(await controller.delete('c1'), isFalse);
      expect(controller.failed, isTrue);
    });
  });
}

class _FailingCarRepository extends FakeCarRepository {
  @override
  Future<void> deleteCar(String carId) async => throw StateError('offline');
}
