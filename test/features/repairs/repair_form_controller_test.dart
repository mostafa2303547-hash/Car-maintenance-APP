import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/models/repair.dart';
import 'package:car_maintenance/core/models/shop.dart';
import 'package:car_maintenance/features/repairs/controllers/repair_form_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_repair_repository.dart';
import '../../fakes/fake_shop_repository.dart';
import '../maintenance/fakes/in_memory_maintenance_data.dart';

final _car = Car(
  id: 'car1',
  name: 'Corolla',
  currentOdometer: 52000,
  lastReadingDate: DateTime(2026, 6, 1),
  createdAt: DateTime(2026, 1, 1),
);

final _oil = Part(
  id: 'oil',
  name: 'Engine oil',
  category: BuiltInCategories.oilFilter,
  intervalKm: 5000,
  lastChangeOdometer: 50000,
  lastChangeDate: DateTime(2026, 1, 1),
);

void main() {
  late InMemoryMaintenanceData data;
  late FakeRepairRepository repairs;
  late FakeShopRepository shops;

  RepairFormController create({Repair? repair}) => RepairFormController(
    selectedCar: data,
    repairs: repairs,
    categories: data,
    shops: shops,
    repair: repair,
    now: () => DateTime(2026, 12, 15, 10, 30),
  );

  /// A valid repair at Fast Fix.
  void fillValid(RepairFormController c) {
    c
      ..updateTitle('  Brake pads  ')
      ..selectCategory(BuiltInCategories.brakes)
      ..selectShop('shop-fast')
      ..updateDate(DateTime(2026, 5, 10))
      ..updateOdometer('51000')
      ..updateCost('1250.50')
      ..updateNotes(' Front pads ');
  }

  setUp(() {
    data = InMemoryMaintenanceData(
      car: _car,
      parts: [_oil],
      categories: const [Category(id: 'gear', name: 'Gearbox')],
    );
    repairs = FakeRepairRepository();
    shops = FakeShopRepository(
      shops: const [Shop(id: 'shop-fast', name: 'Fast Fix')],
    );
  });

  test('loads the categories and the user\'s shops', () async {
    final controller = create();
    expect(controller.isLoading, isTrue);
    await pumpEventQueue();

    expect(controller.isLoading, isFalse);
    expect(controller.hasCar, isTrue);
    expect(controller.categoryKeys, [
      ...BuiltInCategories.all,
      'gear',
      BuiltInCategories.other,
    ]);
    expect(controller.customNameOf('gear'), 'Gearbox');
    expect(controller.shops.single.name, 'Fast Fix');
  });

  test('only the date is pre-filled when adding, with today', () async {
    final controller = create();
    await pumpEventQueue();
    expect(controller.title, isEmpty);
    expect(controller.category, isNull);
    expect(controller.shop, isNull);
    expect(controller.date, DateTime(2026, 12, 15));
    expect(controller.odometerText, isEmpty);
    expect(controller.costText, isEmpty);
  });

  group('validation', () {
    test('no errors show before the first save', () async {
      final controller = create();
      await pumpEventQueue();
      expect(controller.titleError, isNull);
      expect(controller.costError, isNull);
    });

    test('every required field is checked', () async {
      final controller = create();
      await pumpEventQueue();

      expect(controller.save(), isFalse);
      expect(controller.titleError, RepairFormError.titleEmpty);
      expect(controller.categoryError, RepairFormError.categoryMissing);
      // The date starts as today, so it never shows an error.
      expect(controller.dateError, isNull);
      expect(controller.odometerError, RepairFormError.odometerMissing);
      expect(controller.costError, RepairFormError.costMissing);
      expect(repairs.repairs, isEmpty);
    });

    test('a wrong odometer or cost is refused', () async {
      final controller = create();
      await pumpEventQueue();
      fillValid(controller);
      controller
        ..updateOdometer('51.5')
        ..updateCost('12.345');

      expect(controller.save(), isFalse);
      expect(controller.odometerError, RepairFormError.odometerInvalid);
      expect(controller.costError, RepairFormError.costInvalid);
    });

    test('parseCost accepts Western and Arabic numbers', () {
      expect(RepairFormController.parseCost('250'), 250);
      expect(RepairFormController.parseCost('1250.5'), 1250.5);
      expect(RepairFormController.parseCost('1250,50'), 1250.5);
      expect(RepairFormController.parseCost('١٢٥٠٫٥٠'), 1250.5);
      expect(RepairFormController.parseCost('0'), 0);
      expect(RepairFormController.parseCost('-5'), isNull);
      expect(RepairFormController.parseCost('1.234'), isNull);
      expect(RepairFormController.parseCost('abc'), isNull);
      expect(RepairFormController.parseCost(''), isNull);
    });

    test('parseWholeNumber accepts Arabic-Indic digits', () {
      expect(RepairFormController.parseWholeNumber('٥١٠٠٠'), 51000);
      expect(RepairFormController.parseWholeNumber('51,000'), isNull);
    });
  });

  group('saving', () {
    test('saves the repair under the selected car', () async {
      final controller = create();
      await pumpEventQueue();
      fillValid(controller);

      expect(controller.save(), isTrue);
      final saved = repairs.repairs['car1']!.single;
      expect(saved.title, 'Brake pads');
      expect(saved.category, BuiltInCategories.brakes);
      expect(saved.shopId, 'shop-fast');
      expect(saved.date, DateTime(2026, 5, 10));
      expect(saved.odometer, 51000);
      expect(saved.costEgp, 1250.5);
      expect(saved.notes, 'Front pads');
    });

    test('can be saved with no shop and in category Other', () async {
      final controller = create();
      await pumpEventQueue();
      fillValid(controller);
      controller
        ..selectShop(null)
        ..selectCategory(BuiltInCategories.other);

      expect(controller.save(), isTrue);
      final saved = repairs.repairs['car1']!.single;
      expect(saved.shopId, isNull);
      expect(saved.category, BuiltInCategories.other);
    });

    test('adding a repair never changes a part or the odometer', () async {
      final controller = create();
      await pumpEventQueue();
      fillValid(controller);
      controller.save();
      await pumpEventQueue();

      final parts = await data.watchParts('car1').first;
      expect(parts.single.lastChangeOdometer, 50000);
      expect(parts.single.lastChangeDate, DateTime(2026, 1, 1));
      expect(data.selectedCar!.currentOdometer, 52000);
    });

    test('does not save before the data has loaded, or twice', () async {
      final controller = create();
      fillValid(controller);
      expect(controller.save(), isFalse);
      await pumpEventQueue();
      expect(controller.save(), isTrue);
      expect(controller.save(), isFalse);
      expect(repairs.repairs['car1'], hasLength(1));
    });
  });

  group('editing', () {
    final existing = Repair(
      id: 'r1',
      title: 'Oil change',
      category: BuiltInCategories.oilFilter,
      shopId: 'shop-fast',
      date: DateTime(2026, 3, 1),
      odometer: 50000,
      costEgp: 800,
      notes: 'Synthetic',
    );

    setUp(() => repairs.repairs['car1'] = [existing]);

    test('starts with the repair\'s values', () async {
      final controller = create(repair: existing);
      await pumpEventQueue();
      expect(controller.isEditing, isTrue);
      expect(controller.title, 'Oil change');
      expect(controller.category, BuiltInCategories.oilFilter);
      expect(controller.shop?.name, 'Fast Fix');
      expect(controller.odometerText, '50000');
      expect(controller.costText, '800');
      expect(controller.notes, 'Synthetic');
    });

    test('a repair whose shop was deleted shows an empty shop', () async {
      shops.deleteShop('shop-fast');
      final controller = create(repair: existing);
      await pumpEventQueue();

      expect(controller.shop, isNull);
      // Saving keeps what the form shows: no shop.
      expect(controller.save(), isTrue);
      expect(repairs.repairs['car1']!.single.shopId, isNull);
    });

    test('updates the same repair', () async {
      final controller = create(repair: existing);
      await pumpEventQueue();
      controller.updateCost('950.75');

      expect(controller.save(), isTrue);
      final saved = repairs.repairs['car1']!.single;
      expect(saved.id, 'r1');
      expect(saved.costEgp, 950.75);
      expect(saved.title, 'Oil change');
    });

    test('a deleted custom category must be chosen again', () async {
      final controller = create(
        repair: existing.copyWith(category: 'deleted-category'),
      );
      await pumpEventQueue();
      expect(controller.category, isNull);
      expect(controller.save(), isFalse);
      expect(controller.categoryError, RepairFormError.categoryMissing);
    });

    test('delete removes the repair', () async {
      final controller = create(repair: existing);
      await pumpEventQueue();
      expect(controller.delete(), isTrue);
      expect(repairs.repairs['car1'], isEmpty);
      expect(controller.delete(), isFalse);
    });
  });

  test('delete does nothing when adding', () async {
    final controller = create();
    await pumpEventQueue();
    expect(controller.delete(), isFalse);
  });

  test('with no car the form has nothing to save to', () async {
    data = InMemoryMaintenanceData();
    final controller = create();
    await pumpEventQueue();
    expect(controller.hasCar, isFalse);
    expect(controller.isLoading, isFalse);
    fillValid(controller);
    expect(controller.save(), isFalse);
  });
}
