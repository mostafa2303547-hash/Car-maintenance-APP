import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/models/part_status.dart';
import 'package:car_maintenance/core/services/reminder_calculator.dart';
import 'package:car_maintenance/features/maintenance/controllers/reminders_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_maintenance_repositories.dart';

void main() {
  late FakeMaintenanceRepositories repos;
  late RemindersController controller;
  late int notifications;

  RemindersController create({String? initialCategory}) {
    final c = RemindersController(
      selectedCar: repos,
      parts: repos,
      categories: repos,
      now: () => testToday,
      initialCategory: initialCategory,
    );
    c.addListener(() => notifications++);
    return c;
  }

  Future<void> load({
    Car? car,
    List<Part> parts = const [],
    List<Category> categories = const [],
  }) async {
    final theCar = car ?? testCar();
    repos.emitCar(theCar);
    await flushStreams();
    repos.emitParts(theCar.id, parts);
    repos.emitCategories(theCar.id, categories);
    await flushStreams();
  }

  List<String> ids(List<ReminderItem> items) => [
    for (final item in items) item.part.id,
  ];

  // On testCar (52,000 km, 400 km/week, today 1 Jun 2026):
  final timeRed = testPart(
    'time-red',
    BuiltInCategories.electricalAc,
    intervalKm: null,
    intervalMonths: 3,
    lastChangeDate: DateTime(2026, 1, 1),
  ); // due 1 Apr (time)
  final red = testPart(
    'red',
    BuiltInCategories.oilFilter,
    lastChange: 46000,
  ); // 1,000 km over, due ~15 May
  final orange = testPart(
    'orange',
    BuiltInCategories.suspension,
    lastChange: 47400,
  ); // 400 km left
  final greenSoon = testPart('green-soon', BuiltInCategories.tyres); // 53 days
  final greenLate = testPart(
    'green-late',
    BuiltInCategories.brakes,
    lastChange: 51000,
  ); // 70 days

  setUp(() {
    repos = FakeMaintenanceRepositories();
    notifications = 0;
    controller = create();
  });

  tearDown(() => controller.dispose());

  test('most urgent first: red, orange, green, then soonest due', () async {
    await load(parts: [greenLate, red, greenSoon, orange, timeRed]);
    expect(ids(controller.items), [
      'time-red', // red, due earliest
      'red',
      'orange',
      'green-soon',
      'green-late',
    ]);
  });

  test('with no due dates, the lowest km left comes first', () async {
    await load(
      car: testCar(weeklyKm: null),
      parts: [
        testPart('1000-left', BuiltInCategories.tyres, lastChange: 48000),
        testPart('800-left', BuiltInCategories.brakes, lastChange: 47800),
      ],
    );
    expect(ids(controller.items), ['800-left', '1000-left']);
  });

  test('chip counts: All, then categories with parts in grid order', () async {
    await load(
      categories: const [
        Category(id: 'c1', name: 'Battery'),
        Category(id: 'c2', name: 'Gearbox'),
      ],
      parts: [
        testPart('b1', BuiltInCategories.brakes),
        testPart('custom', 'c1'),
        testPart('b2', BuiltInCategories.brakes),
        testPart('oil', BuiltInCategories.oilFilter),
      ],
    );
    expect(controller.totalCount, 4);
    expect(
      [for (final f in controller.filters) (f.key, f.customName, f.count)],
      [
        (BuiltInCategories.oilFilter, null, 1),
        (BuiltInCategories.brakes, null, 2),
        ('c1', 'Battery', 1),
      ],
    );
  });

  test('selecting a category filters the list and notifies', () async {
    await load(
      parts: [greenLate, red, testPart('b2', BuiltInCategories.brakes)],
    );
    final before = notifications;

    controller.selectCategory(BuiltInCategories.brakes);
    expect(notifications, greaterThan(before));
    expect(controller.selectedCategory, BuiltInCategories.brakes);
    expect(ids(controller.items), ['b2', 'green-late']);
    expect(controller.totalCount, 3);

    controller.selectCategory(null);
    expect(controller.items, hasLength(3));
  });

  test('can start on a category (See all from a selected chip)', () async {
    controller.dispose();
    controller = create(initialCategory: BuiltInCategories.brakes);
    await load(parts: [greenLate, red]);
    expect(controller.selectedCategory, BuiltInCategories.brakes);
    expect(ids(controller.items), ['green-late']);
  });

  test('starting on a category with no parts shows All', () async {
    controller.dispose();
    controller = create(initialCategory: BuiltInCategories.tyres);
    await load(parts: [greenLate, red]);
    expect(controller.selectedCategory, isNull);
    expect(controller.items, hasLength(2));
  });

  test('when the selected category loses its last part, back to All', () async {
    await load(parts: [greenLate, red]);
    controller.selectCategory(BuiltInCategories.brakes);

    repos.emitParts('car1', [red]);
    await flushStreams();

    expect(controller.selectedCategory, isNull);
    expect(ids(controller.items), ['red']);
  });

  test('switching car goes back to All', () async {
    await load(parts: [greenLate, red]);
    controller.selectCategory(BuiltInCategories.brakes);

    await load(
      car: testCar(id: 'car2'),
      parts: [greenLate, greenSoon],
    );

    expect(controller.car!.id, 'car2');
    expect(controller.selectedCategory, isNull);
    expect(controller.items, hasLength(2));
  });

  test('the preview holds the 3 most urgent', () async {
    await load(parts: [greenLate, red, greenSoon, orange, timeRed]);
    expect(RemindersController.previewCount, 3);
    expect(ids(controller.previewItems), ['time-red', 'red', 'orange']);
  });

  test('each item carries the calculator text and progress', () async {
    await load(
      categories: const [Category(id: 'c1', name: 'Battery')],
      parts: [greenSoon, timeRed, testPart('custom', 'c1')],
    );
    final byId = {for (final item in controller.items) item.part.id: item};

    final soon = byId['green-soon']!;
    expect(soon.reminder.status, PartStatus.notYetDue);
    expect(soon.reminder.textKind, ReminderTextKind.kmFirst);
    expect(soon.reminder.daysLeft, 53);
    expect(soon.reminder.usedPercent, 40);
    expect(soon.customCategoryName, isNull);

    expect(byId['time-red']!.reminder.textKind, ReminderTextKind.dueTime);
    expect(byId['time-red']!.reminder.usedPercent, 100);
    expect(byId['custom']!.customCategoryName, 'Battery');
  });

  test(
    'parts of an unknown category or with no interval are left out',
    () async {
      await load(
        parts: [
          red,
          testPart('orphan', 'deleted-category'),
          testPart('bad', BuiltInCategories.tyres, intervalKm: null),
        ],
      );
      expect(controller.totalCount, 1);
      expect(ids(controller.items), ['red']);
      expect(controller.filters, hasLength(1));
    },
  );

  test('is loading until everything arrives; no car means nothing', () async {
    expect(controller.isLoading, isTrue);
    expect(controller.items, isEmpty);

    repos.emitCar(null);
    await flushStreams();
    expect(controller.isLoading, isFalse);
    expect(controller.hasCar, isFalse);
    expect(controller.totalCount, 0);
  });

  test('a stream error stops loading and shows the error', () async {
    repos.emitCar(testCar());
    await flushStreams();
    repos.emitPartsError('car1');
    await flushStreams();
    expect(controller.hasError, isTrue);
    expect(controller.isLoading, isFalse);
  });
}
