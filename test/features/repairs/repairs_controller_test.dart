import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/repair.dart';
import 'package:car_maintenance/core/models/shop.dart';
import 'package:car_maintenance/features/repairs/controllers/repairs_controller.dart';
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

Repair _repair(
  String id,
  String category,
  double cost,
  DateTime date, {
  String? shopId,
}) => Repair(
  id: id,
  title: 'Repair $id',
  category: category,
  shopId: shopId,
  date: date,
  odometer: 50000,
  costEgp: cost,
);

void main() {
  late InMemoryMaintenanceData data;
  late FakeRepairRepository repairs;
  late FakeShopRepository shops;

  RepairsController create() => RepairsController(
    selectedCar: data,
    repairs: repairs,
    categories: data,
    shops: shops,
    now: () => DateTime(2026, 12, 15),
  );

  setUp(() {
    data = InMemoryMaintenanceData(
      car: _car,
      categories: const [Category(id: 'gear', name: 'Gearbox')],
    );
    shops = FakeShopRepository(
      shops: const [Shop(id: 'fast', name: 'Fast Fix')],
    );
    repairs = FakeRepairRepository()
      ..repairs['car1'] = [
        _repair(
          'a',
          BuiltInCategories.brakes,
          1500,
          DateTime(2026, 11, 1),
          shopId: 'fast',
        ),
        _repair('b', 'gear', 3000, DateTime(2026, 3, 1)),
        _repair(
          'c',
          BuiltInCategories.brakes,
          500,
          DateTime(2025, 5, 1),
          shopId: 'gone',
        ),
      ]
      // Another car's repair never shows.
      ..repairs['car2'] = [
        _repair('x', BuiltInCategories.tyres, 9999, DateTime(2026, 1, 1)),
      ];
  });

  test(
    'shows the selected car\'s repairs, newest first, with totals',
    () async {
      final controller = create();
      expect(controller.isLoading, isTrue);
      await pumpEventQueue();

      expect(controller.isLoading, isFalse);
      expect([for (final r in controller.repairs) r.id], ['a', 'b', 'c']);
      expect(controller.totals.totalCost, 5000);
      expect(controller.totals.count, 3);
      expect(controller.totals.thisYearCost, 4500);
      expect(controller.totals.thisYearCount, 2);
    },
  );

  test('shop names: a deleted shop shows none', () async {
    final controller = create();
    await pumpEventQueue();
    final byId = {for (final r in controller.repairs) r.id: r};
    expect(controller.shopNameOf(byId['a']!), 'Fast Fix');
    expect(controller.shopNameOf(byId['b']!), isNull);
    expect(controller.shopNameOf(byId['c']!), isNull);
  });

  test('category chips with counts, custom names included', () async {
    final controller = create();
    await pumpEventQueue();
    final chips = {
      for (final f in controller.categoryFilters)
        f.key: (f.count, f.customName),
    };
    expect(chips, {
      BuiltInCategories.brakes: (2, null),
      'gear': (1, 'Gearbox'),
    });
    expect(controller.allCount, 3);
  });

  test(
    'search, category and More filters change the list and totals',
    () async {
      final controller = create();
      await pumpEventQueue();

      controller.updateQuery('fast');
      expect([for (final r in controller.repairs) r.id], ['a']);
      expect(controller.totals.totalCost, 1500);

      controller
        ..updateQuery('')
        ..selectCategory(BuiltInCategories.brakes);
      expect([for (final r in controller.repairs) r.id], ['a', 'c']);

      controller.applyMoreFilters(maxCost: 1000);
      expect([for (final r in controller.repairs) r.id], ['c']);
      expect(controller.filter.moreFiltersCount, 1);

      controller.clearFilters();
      expect(controller.repairs, hasLength(3));
      expect(controller.filter.isEmpty, isTrue);
    },
  );

  test('a new repair shows at once', () async {
    final controller = create();
    await pumpEventQueue();
    repairs.addRepair(
      'car1',
      _repair('', BuiltInCategories.tyres, 2000, DateTime(2026, 12, 1)),
    );
    await pumpEventQueue();
    expect(controller.repairs, hasLength(4));
    expect(controller.totals.totalCost, 7000);
  });

  test('with no car there is nothing to show', () async {
    data = InMemoryMaintenanceData();
    final controller = create();
    await pumpEventQueue();
    expect(controller.isLoading, isFalse);
    expect(controller.hasCar, isFalse);
    expect(controller.repairs, isEmpty);
  });

  test(
    'spending insights follow the filters and match the list total',
    () async {
      final controller = create();
      await pumpEventQueue();
      expect(controller.insights.total, controller.totals.totalCost);

      controller.selectCategory(BuiltInCategories.brakes);
      expect(controller.insights.total, 2000);
      expect(controller.insights.total, controller.totals.totalCost);
      // The deleted shop 'gone' counts as no shop.
      expect([for (final g in controller.insights.byShop) g.key], ['fast', '']);
    },
  );
}
