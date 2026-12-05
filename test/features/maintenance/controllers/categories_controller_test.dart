import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/models/part_status.dart';
import 'package:car_maintenance/core/services/reminder_calculator.dart';
import 'package:car_maintenance/features/maintenance/controllers/categories_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_maintenance_repositories.dart';

void main() {
  late FakeMaintenanceRepositories repos;
  late CategoriesController controller;
  late int notifications;

  CategoriesController create({DateTime? now}) {
    final c = CategoriesController(
      selectedCar: repos,
      parts: repos,
      categories: repos,
      now: () => now ?? testToday,
    );
    c.addListener(() => notifications++);
    return c;
  }

  /// Sends car1 with [parts] and [categories], then lets them arrive.
  Future<void> load({
    List<Part> parts = const [],
    List<Category> categories = const [],
  }) async {
    repos.emitCar(testCar());
    await flushStreams();
    repos.emitParts('car1', parts);
    repos.emitCategories('car1', categories);
    await flushStreams();
  }

  CategoryTile tileOf(String key) =>
      controller.tiles.firstWhere((tile) => tile.key == key);

  setUp(() {
    repos = FakeMaintenanceRepositories();
    notifications = 0;
    controller = create();
  });

  tearDown(() => controller.dispose());

  test('is loading until the car, its parts and categories arrive', () async {
    expect(controller.isLoading, isTrue);

    repos.emitCar(testCar());
    await flushStreams();
    expect(controller.isLoading, isTrue);
    expect(controller.hasCar, isTrue);

    repos.emitParts('car1', []);
    await flushStreams();
    expect(controller.isLoading, isTrue);

    repos.emitCategories('car1', []);
    await flushStreams();
    expect(controller.isLoading, isFalse);
    expect(controller.tiles, hasLength(6));
  });

  test('no selected car: not loading, no tiles', () async {
    repos.emitCar(null);
    await flushStreams();
    expect(controller.isLoading, isFalse);
    expect(controller.hasCar, isFalse);
    expect(controller.tiles, isEmpty);
  });

  test(
    'a car with no parts shows the 6 built-in categories, all empty',
    () async {
      await load();
      expect([
        for (final tile in controller.tiles) tile.key,
      ], BuiltInCategories.all);
      for (final tile in controller.tiles) {
        expect(tile.isBuiltIn, isTrue);
        expect(tile.status, PartStatus.noParts);
        expect(tile.partCount, 0);
        expect(tile.worstPart, isNull);
        expect(tile.worstReminder, isNull);
      }
    },
  );

  test('one red and one green part: the category is red and shows the red '
      'part', () async {
    await load(
      parts: [
        testPart('green', BuiltInCategories.oilFilter),
        testPart('red', BuiltInCategories.oilFilter, lastChange: 46000),
      ],
    );
    final tile = tileOf(BuiltInCategories.oilFilter);
    expect(tile.status, PartStatus.due);
    expect(tile.partCount, 2);
    expect(tile.worstPart!.id, 'red');
    expect(tile.worstReminder!.textKind, ReminderTextKind.dueKm);
    expect(tile.worstReminder!.kmOver, 1000);
    expect(tileOf(BuiltInCategories.tyres).status, PartStatus.noParts);
  });

  test('two green parts: shows the one due soonest', () async {
    await load(
      parts: [
        testPart('later', BuiltInCategories.brakes, lastChange: 51000),
        testPart('sooner', BuiltInCategories.brakes),
      ],
    );
    final tile = tileOf(BuiltInCategories.brakes);
    expect(tile.status, PartStatus.notYetDue);
    expect(tile.worstPart!.id, 'sooner');
    expect(tile.worstReminder!.textKind, ReminderTextKind.kmFirst);
    expect(tile.worstReminder!.daysLeft, 53);
    expect(tile.worstReminder!.kmLeft, 3000);
  });

  test('custom categories come after the built-in ones', () async {
    await load(
      categories: const [
        Category(id: 'c1', name: 'Battery'),
        Category(id: 'c2', name: 'Gearbox'),
      ],
      parts: [testPart('p1', 'c2', lastChange: 46000)],
    );
    expect(controller.tiles, hasLength(8));
    expect(controller.tiles[6].key, 'c1');
    expect(controller.tiles[6].customName, 'Battery');
    expect(controller.tiles[6].isBuiltIn, isFalse);
    expect(controller.tiles[6].status, PartStatus.noParts);
    expect(controller.tiles[7].customName, 'Gearbox');
    expect(controller.tiles[7].status, PartStatus.due);
  });

  test(
    'parts of an unknown category or with no interval are left out',
    () async {
      await load(
        parts: [
          testPart('orphan', 'deleted-category'),
          testPart('bad', BuiltInCategories.tyres, intervalKm: null),
        ],
      );
      expect(controller.tiles, hasLength(6));
      for (final tile in controller.tiles) {
        expect(tile.partCount, 0);
      }
    },
  );

  test('a new part list rebuilds the tiles and notifies', () async {
    await load();
    final before = notifications;

    repos.emitParts('car1', [testPart('p1', BuiltInCategories.tyres)]);
    await flushStreams();

    expect(notifications, greaterThan(before));
    expect(tileOf(BuiltInCategories.tyres).status, PartStatus.notYetDue);
  });

  test('switching car listens to the new car only', () async {
    await load(parts: [testPart('p1', BuiltInCategories.tyres)]);

    repos.emitCar(testCar(id: 'car2'));
    await flushStreams();
    expect(repos.partsHaveListener('car1'), isFalse);
    expect(repos.categoriesHaveListener('car1'), isFalse);
    expect(repos.partsHaveListener('car2'), isTrue);
    expect(controller.isLoading, isTrue);
    expect(controller.tiles, isEmpty);

    repos.emitParts('car2', []);
    repos.emitCategories('car2', const [Category(id: 'c9', name: 'Battery')]);
    await flushStreams();
    expect(controller.car!.id, 'car2');
    expect(controller.tiles, hasLength(7));
    expect(tileOf(BuiltInCategories.tyres).status, PartStatus.noParts);
  });

  test(
    'a new odometer reading updates the status without reloading parts',
    () async {
      await load(parts: [testPart('p1', BuiltInCategories.oilFilter)]);
      expect(tileOf(BuiltInCategories.oilFilter).status, PartStatus.notYetDue);

      repos.emitCar(testCar(odometer: 55500));
      await flushStreams();

      expect(repos.partsHaveListener('car1'), isTrue);
      expect(controller.isLoading, isFalse);
      expect(tileOf(BuiltInCategories.oilFilter).status, PartStatus.due);
    },
  );

  test('time limits use the injected today', () async {
    // 1 Dec 2025 + 6 months = 1 Jun 2026 (testToday); notify on 14 May.
    final part = testPart(
      'p1',
      BuiltInCategories.suspension,
      intervalKm: null,
      intervalMonths: 6,
      lastChangeDate: DateTime(2025, 12, 1),
    );
    await load(parts: [part]);
    expect(tileOf(BuiltInCategories.suspension).status, PartStatus.due);

    controller.dispose();
    controller = create(now: DateTime(2026, 5, 1));
    await load(parts: [part]);
    expect(tileOf(BuiltInCategories.suspension).status, PartStatus.notYetDue);
  });

  test('a car stream error stops loading and shows the error', () async {
    repos.emitCarError();
    await flushStreams();
    expect(controller.hasError, isTrue);
    expect(controller.isLoading, isFalse);
  });

  test('a parts stream error stops loading and shows the error', () async {
    repos.emitCar(testCar());
    await flushStreams();
    repos.emitPartsError('car1');
    await flushStreams();
    expect(controller.hasError, isTrue);
    expect(controller.isLoading, isFalse);
  });

  test('dispose stops listening', () async {
    await load();
    final c = controller;
    controller = create(); // tearDown disposes this one
    c.dispose();
    expect(repos.partsHaveListener('car1'), isFalse);
    expect(repos.categoriesHaveListener('car1'), isFalse);
  });

  group('custom categories', () {
    const battery = Category(id: 'c1', name: 'Battery');

    test('adds a trimmed name to the selected car', () async {
      await load();
      expect(controller.addCategory('  Battery '), isTrue);
      expect(repos.addedCategories, [('car1', 'Battery')]);
    });

    test('"Battery" on car A does not appear on car B', () async {
      await load(categories: const [battery]);
      expect(controller.tiles.map((t) => t.customName), contains('Battery'));

      repos.emitCar(testCar(id: 'car2'));
      await flushStreams();
      repos.emitParts('car2', const []);
      repos.emitCategories('car2', const []);
      await flushStreams();

      expect(controller.car!.id, 'car2');
      expect(controller.customCategories, isEmpty);
      expect(controller.tiles, hasLength(BuiltInCategories.all.length));
      // A name only has to be unique on its own car.
      expect(controller.checkCategoryName('Battery'), isNull);
      controller.addCategory('Wipers');
      expect(repos.addedCategories, [('car2', 'Wipers')]);
    });

    test('an empty name is not accepted', () async {
      await load();
      expect(controller.checkCategoryName(''), CategoryNameError.empty);
      expect(controller.checkCategoryName('   '), CategoryNameError.empty);
      expect(controller.addCategory('  '), isFalse);
      expect(repos.addedCategories, isEmpty);
    });

    test('a name the car already has is taken, case ignored', () async {
      await load(
        categories: const [
          battery,
          Category(id: 'c2', name: 'AC'),
        ],
      );
      expect(controller.checkCategoryName('battery '), CategoryNameError.taken);
      expect(controller.addCategory('BATTERY'), isFalse);
      expect(repos.addedCategories, isEmpty);

      // Renaming may keep its own name, but not take another one's.
      expect(controller.checkCategoryName('battery', renamingId: 'c1'), isNull);
      expect(
        controller.checkCategoryName('ac', renamingId: 'c1'),
        CategoryNameError.taken,
      );
    });

    test(
      'renames with the trimmed new name; unchanged writes nothing',
      () async {
        await load(categories: const [battery]);
        expect(await controller.renameCategory('c1', ' Car battery '), isTrue);
        final (carId, category, name) = repos.renamedCategories.single;
        expect(carId, 'car1');
        expect(category.id, 'c1');
        expect(category.name, 'Battery');
        expect(name, 'Car battery');

        expect(await controller.renameCategory('c1', 'Battery '), isTrue);
        expect(repos.renamedCategories, hasLength(1));

        expect(await controller.renameCategory('c1', ''), isFalse);
        expect(repos.renamedCategories, hasLength(1));
      },
    );

    test('deletes the category; partCountOf counts its parts', () async {
      await load(
        categories: const [battery],
        parts: [
          testPart('b1', 'c1'),
          testPart('b2', 'c1', intervalKm: null), // no interval: still counted
          testPart('oil', BuiltInCategories.oilFilter),
        ],
      );
      expect(controller.partCountOf('c1'), 2);
      expect(controller.partCountOf(BuiltInCategories.tyres), 0);

      expect(await controller.deleteCategory('c1'), isTrue);
      expect(repos.deletedCategories, [('car1', 'c1')]);
    });

    test('built-in categories cannot be renamed or deleted', () async {
      await load(categories: const [battery]);
      for (final key in BuiltInCategories.all) {
        expect(tileOf(key).isBuiltIn, isTrue);
        expect(await controller.renameCategory(key, 'New name'), isFalse);
        expect(await controller.deleteCategory(key), isFalse);
      }
      expect(tileOf('c1').isBuiltIn, isFalse);
      expect(await controller.deleteCategory('unknown'), isFalse);
      expect(repos.renamedCategories, isEmpty);
      expect(repos.deletedCategories, isEmpty);
    });

    test('nothing is added while loading or without a car', () async {
      expect(controller.addCategory('Battery'), isFalse);
      repos.emitCar(null);
      await flushStreams();
      expect(controller.addCategory('Battery'), isFalse);
      expect(repos.addedCategories, isEmpty);
    });
  });
}
