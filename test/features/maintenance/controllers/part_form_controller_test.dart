import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/features/maintenance/controllers/part_form_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_maintenance_repositories.dart';

void main() {
  late FakeMaintenanceRepositories repos;
  late PartFormController controller;
  late int notifications;

  PartFormController create({
    String? initialCategory,
    Part? part,
    DateTime Function()? now,
  }) {
    final c = PartFormController(
      selectedCar: repos,
      parts: repos,
      categories: repos,
      initialCategory: initialCategory,
      part: part,
      now: now ?? () => testToday,
    );
    c.addListener(() => notifications++);
    return c;
  }

  /// Sends testCar (52,000 km) with [categories].
  Future<void> load({List<Category> categories = const []}) async {
    repos.emitCar(testCar());
    await flushStreams();
    repos.emitParts('car1', const []);
    repos.emitCategories('car1', categories);
    await flushStreams();
  }

  /// Fills in a valid part: 5,000 km, 50,000 km on 1 Jan 2026, notify 10%.
  void fillValid(PartFormController c) {
    c
      ..updateName('Engine oil')
      ..updateIntervalKm('5000')
      ..updateLastChangeOdometer('50000')
      ..updateLastChangeDate(DateTime(2026, 1, 1));
  }

  final oil = testPart(
    'oil',
    BuiltInCategories.oilFilter,
    intervalMonths: 6,
  ).copyWith(name: 'Engine oil', notifyPercent: 15);

  setUp(() {
    repos = FakeMaintenanceRepositories();
    notifications = 0;
    controller = create(initialCategory: BuiltInCategories.brakes);
  });

  tearDown(() => controller.dispose());

  test('adding pre-fills only the category and 10%', () async {
    await load();
    expect(controller.isEditing, isFalse);
    expect(controller.category, BuiltInCategories.brakes);
    expect(controller.notifyPercentText, '${Part.defaultNotifyPercent}');
    expect(controller.notifyPercentText, '10');
    expect(controller.name, isEmpty);
    expect(controller.intervalKmText, isEmpty);
    expect(controller.intervalMonthsText, isEmpty);
    expect(controller.lastChangeOdometerText, isEmpty);
    expect(controller.lastChangeDate, isNull);
  });

  test('editing starts with the part\'s values', () async {
    controller.dispose();
    controller = create(part: oil);
    await load();
    expect(controller.isEditing, isTrue);
    expect(controller.name, 'Engine oil');
    expect(controller.category, BuiltInCategories.oilFilter);
    expect(controller.intervalKmText, '5000');
    expect(controller.intervalMonthsText, '6');
    expect(controller.lastChangeOdometerText, '50000');
    expect(controller.lastChangeDate, DateTime(2026, 1, 1));
    expect(controller.notifyPercentText, '15');
  });

  test('no errors before the first save; an empty form shows them', () async {
    await load();
    expect(controller.nameError, isNull);
    expect(controller.intervalKmError, isNull);
    expect(controller.odometerError, isNull);
    expect(controller.dateError, isNull);

    expect(controller.save(), isFalse);
    expect(controller.nameError, PartFormError.nameEmpty);
    expect(controller.categoryError, isNull);
    expect(controller.intervalKmError, PartFormError.intervalMissing);
    expect(controller.intervalMonthsError, PartFormError.intervalMissing);
    expect(controller.odometerError, PartFormError.odometerMissing);
    expect(controller.dateError, PartFormError.dateMissing);
    expect(controller.notifyPercentError, isNull);
    expect(repos.addedParts, isEmpty);
  });

  test('a name of only spaces is empty; a saved name is trimmed', () async {
    await load();
    fillValid(controller);
    controller.updateName('   ');
    expect(controller.save(), isFalse);
    expect(controller.nameError, PartFormError.nameEmpty);

    controller.updateName('  Engine oil ');
    expect(controller.save(), isTrue);
    expect(repos.addedParts.single.$2.name, 'Engine oil');
  });

  group('intervals', () {
    Future<void> saveWith(String km, String months) async {
      await load();
      fillValid(controller);
      controller
        ..updateIntervalKm(km)
        ..updateIntervalMonths(months);
      controller.save();
    }

    test('km only is fine', () async {
      await saveWith('5000', '');
      expect(repos.addedParts.single.$2.intervalKm, 5000);
      expect(repos.addedParts.single.$2.intervalMonths, isNull);
    });

    test('months only is fine', () async {
      await saveWith('', '6');
      expect(repos.addedParts.single.$2.intervalKm, isNull);
      expect(repos.addedParts.single.$2.intervalMonths, 6);
    });

    test('both are fine', () async {
      await saveWith('5000', '6');
      expect(repos.addedParts, hasLength(1));
    });

    test('neither is an error', () async {
      await saveWith('', ' ');
      expect(repos.addedParts, isEmpty);
      expect(controller.intervalKmError, PartFormError.intervalMissing);
      expect(controller.intervalMonthsError, PartFormError.intervalMissing);
    });

    test('0 or not a number is invalid', () async {
      await saveWith('0', '6x');
      expect(repos.addedParts, isEmpty);
      expect(controller.intervalKmError, PartFormError.numberInvalid);
      expect(controller.intervalMonthsError, PartFormError.numberInvalid);
    });
  });

  test('the odometer cannot be above the current one', () async {
    await load();
    fillValid(controller);
    controller.updateLastChangeOdometer('52001');
    expect(controller.save(), isFalse);
    expect(controller.odometerError, PartFormError.odometerAboveCurrent);
    expect(controller.currentOdometer, 52000);

    controller.updateLastChangeOdometer('52000');
    expect(controller.odometerError, isNull);
    expect(controller.save(), isTrue);
  });

  test('the date cannot be in the future; later today is fine', () async {
    controller.dispose();
    controller = create(
      initialCategory: BuiltInCategories.brakes,
      now: () => DateTime(2026, 6, 1, 9),
    );
    await load();
    fillValid(controller);
    controller.updateLastChangeDate(DateTime(2026, 6, 2));
    expect(controller.save(), isFalse);
    expect(controller.dateError, PartFormError.dateInFuture);
    expect(controller.latestDate, DateTime(2026, 6, 1));

    controller.updateLastChangeDate(DateTime(2026, 6, 1, 23, 59));
    expect(controller.dateError, isNull);
    expect(controller.save(), isTrue);
  });

  test('remind me before: 1 to 50', () async {
    await load();
    fillValid(controller);
    controller.save(); // shows errors from here on
    for (final (text, ok) in [
      ('0', false),
      ('51', false),
      ('', false),
      ('1', true),
      ('50', true),
    ]) {
      controller.updateNotifyPercent(text);
      expect(
        controller.notifyPercentError,
        ok ? isNull : PartFormError.notifyPercentOutOfRange,
        reason: '"$text"',
      );
    }
  });

  test('reads Arabic-Indic digits', () {
    expect(PartFormController.parseWholeNumber('٥٠٠٠'), 5000);
    expect(PartFormController.parseWholeNumber('۱۲'), 12);
    expect(PartFormController.parseWholeNumber(' 42 '), 42);
    expect(PartFormController.parseWholeNumber('4,2'), isNull);
    expect(PartFormController.parseWholeNumber('-3'), isNull);
    expect(PartFormController.parseWholeNumber(''), isNull);
  });

  test('a valid add saves the right part', () async {
    await load();
    fillValid(controller);
    controller
      ..updateIntervalMonths('١٢')
      ..updateNotifyPercent('20');

    expect(controller.save(), isTrue);
    final (carId, part) = repos.addedParts.single;
    expect(carId, 'car1');
    expect(part.name, 'Engine oil');
    expect(part.category, BuiltInCategories.brakes);
    expect(part.intervalKm, 5000);
    expect(part.intervalMonths, 12);
    expect(part.lastChangeOdometer, 50000);
    expect(part.lastChangeDate, DateTime(2026, 1, 1));
    expect(part.notifyPercent, 20);
    expect(repos.updatedParts, isEmpty);
  });

  test('a valid edit updates the same part', () async {
    controller.dispose();
    controller = create(part: oil);
    await load();
    controller
      ..updateName('Synthetic oil')
      ..updateIntervalMonths('');

    expect(controller.save(), isTrue);
    final (carId, part) = repos.updatedParts.single;
    expect(carId, 'car1');
    expect(part.id, 'oil');
    expect(part.name, 'Synthetic oil');
    expect(part.intervalMonths, isNull);
    expect(part.notifyPercent, 15);
    expect(repos.addedParts, isEmpty);
  });

  test('once saved, a second save or a delete does nothing', () async {
    // Save and the keyboard's Done can both fire before the form closes.
    await load();
    fillValid(controller);

    expect(controller.save(), isTrue);
    expect(controller.save(), isFalse);
    expect(controller.delete(), isFalse);
    expect(repos.addedParts, hasLength(1));
    expect(repos.deletedParts, isEmpty);
  });

  test('after the first save, fixing a field clears its error', () async {
    await load();
    controller.save();
    final before = notifications;

    controller.updateName('Engine oil');
    expect(notifications, greaterThan(before));
    expect(controller.nameError, isNull);
    expect(controller.dateError, PartFormError.dateMissing);
  });

  test('categories: built-in, then custom; a deleted one is missing', () async {
    controller.dispose();
    controller = create(initialCategory: 'c1');
    await load(
      categories: const [Category(id: 'c1', name: 'Battery')],
    );
    expect(controller.categoryKeys, [...BuiltInCategories.all, 'c1']);
    expect(controller.category, 'c1');

    repos.emitCategories('car1', const []);
    await flushStreams();
    expect(controller.category, isNull);
    fillValid(controller);
    expect(controller.save(), isFalse);
    expect(controller.categoryError, PartFormError.categoryMissing);

    controller.selectCategoryKey(BuiltInCategories.tyres);
    expect(controller.categoryError, isNull);
    expect(controller.save(), isTrue);
    expect(repos.addedParts.single.$2.category, BuiltInCategories.tyres);
  });

  test(
    'delete removes the edited part; adding has nothing to delete',
    () async {
      await load();
      expect(controller.delete(), isFalse);
      expect(repos.deletedParts, isEmpty);

      controller.dispose();
      controller = create(part: oil);
      await load();
      expect(controller.delete(), isTrue);
      expect(repos.deletedParts.single, ('car1', 'oil'));
    },
  );

  test('cannot save while loading or without a car', () async {
    fillValid(controller);
    expect(controller.save(), isFalse);

    repos.emitCar(null);
    await flushStreams();
    expect(controller.hasCar, isFalse);
    expect(controller.save(), isFalse);
    expect(repos.addedParts, isEmpty);
  });

  test('saves only once', () async {
    await load();
    fillValid(controller);
    expect(controller.save(), isTrue);
    expect(controller.save(), isFalse);
    expect(repos.addedParts, hasLength(1));
  });
}
