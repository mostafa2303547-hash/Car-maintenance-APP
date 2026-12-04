import 'package:car_maintenance/core/models/app_user.dart';
import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/odometer_reading.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/models/repair.dart';
import 'package:car_maintenance/core/models/shop.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final date = DateTime(2026, 12, 3);

  test('the built-in category keys match CLAUDE.md', () {
    expect(BuiltInCategories.all, [
      'oilFilter',
      'tyres',
      'brakes',
      'motorService',
      'suspension',
      'electricalAc',
    ]);
    expect(BuiltInCategories.other, 'other');
  });

  group('Car', () {
    final car = Car(
      id: 'car1',
      name: 'Corolla',
      currentOdometer: 52000,
      lastReadingDate: date,
      weeklyKm: 400,
      createdAt: date,
    );

    test('survives toMap and fromMap', () {
      final copy = Car.fromMap('car1', car.toMap());
      expect(copy.id, 'car1');
      expect(copy.toMap(), car.toMap());
    });

    test('weeklyKm is optional', () {
      final noWeekly = car.copyWith(weeklyKm: () => null);
      expect(noWeekly.weeklyKm, isNull);
      expect(Car.fromMap('car1', noWeekly.toMap()).weeklyKm, isNull);
    });

    test('has no plate', () {
      expect(car.toMap().containsKey('plate'), isFalse);
    });
  });

  test('Category survives toMap and fromMap', () {
    const category = Category(id: 'cat1', name: 'Gearbox');
    final copy = Category.fromMap('cat1', category.toMap());
    expect(copy.id, 'cat1');
    expect(copy.name, 'Gearbox');
  });

  group('Part', () {
    final part = Part(
      id: 'part1',
      name: 'Engine oil',
      category: BuiltInCategories.oilFilter,
      intervalKm: 5000,
      lastChangeOdometer: 50000,
      lastChangeDate: date,
    );

    test('notifyPercent defaults to 10', () {
      expect(part.notifyPercent, 10);
      expect(Part.defaultNotifyPercent, 10);
      expect(Part.minNotifyPercent, 1);
      expect(Part.maxNotifyPercent, 50);
    });

    test('survives toMap and fromMap', () {
      final copy = Part.fromMap('part1', part.toMap());
      expect(copy.id, 'part1');
      expect(copy.toMap(), part.toMap());
    });

    test('takes a custom category id', () {
      final custom = part.copyWith(category: 'cat1');
      expect(Part.fromMap('part1', custom.toMap()).category, 'cat1');
    });

    test('either interval can be empty', () {
      final byTime = part.copyWith(
        intervalKm: () => null,
        intervalMonths: () => 6,
      );
      final copy = Part.fromMap('part1', byTime.toMap());
      expect(copy.intervalKm, isNull);
      expect(copy.intervalMonths, 6);
    });
  });

  test('OdometerReading survives toMap and fromMap', () {
    final reading = OdometerReading(
      id: 'r1',
      value: 52000,
      date: date,
      source: ReadingSource.camera,
    );
    final copy = OdometerReading.fromMap('r1', reading.toMap());
    expect(copy.toMap(), reading.toMap());
    expect(reading.toMap()['source'], 'camera');
  });

  group('Repair', () {
    final repair = Repair(
      id: 'rep1',
      title: 'Brake pads',
      category: BuiltInCategories.brakes,
      shopId: 'shop1',
      date: date,
      odometer: 51000,
      costEgp: 1250.5,
      notes: 'Front only',
    );

    test('survives toMap and fromMap', () {
      final copy = Repair.fromMap('rep1', repair.toMap());
      expect(copy.toMap(), repair.toMap());
    });

    test('takes the "other" category and no shop', () {
      final other = repair.copyWith(
        category: BuiltInCategories.other,
        shopId: () => null,
      );
      final copy = Repair.fromMap('rep1', other.toMap());
      expect(copy.category, 'other');
      expect(copy.shopId, isNull);
    });

    test('reads a whole-number cost as double and missing notes as empty', () {
      final map = repair.toMap()
        ..['costEgp'] = 250
        ..remove('notes');
      final copy = Repair.fromMap('rep1', map);
      expect(copy.costEgp, 250.0);
      expect(copy.notes, '');
    });
  });

  group('Shop', () {
    const shop = Shop(
      id: 'shop1',
      name: 'Ahmed Garage',
      mapsUrl: 'https://maps.app.goo.gl/example',
      worksOn: [BuiltInCategories.brakes, 'Gearbox'],
    );

    test('survives toMap and fromMap', () {
      final copy = Shop.fromMap('shop1', shop.toMap());
      expect(copy.toMap(), shop.toMap());
    });

    test('has only name, Maps link and worksOn', () {
      expect(
        shop.toMap().keys,
        unorderedEquals(['name', 'mapsUrl', 'worksOn']),
      );
    });

    test('missing worksOn reads as empty', () {
      expect(Shop.fromMap('shop1', {'name': 'X'}).worksOn, isEmpty);
    });
  });

  group('AppUser', () {
    const user = AppUser(
      id: 'uid1',
      name: 'Mostafa',
      email: 'test@example.com',
      language: 'ar',
      selectedCarId: 'car1',
    );

    test('survives toMap and fromMap', () {
      expect(AppUser.fromMap('uid1', user.toMap()).toMap(), user.toMap());
    });

    test('selected car can be cleared', () {
      expect(user.copyWith(selectedCarId: () => null).selectedCarId, isNull);
    });
  });
}
