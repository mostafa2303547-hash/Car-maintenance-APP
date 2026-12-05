import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/core/models/part_status.dart';
import 'package:car_maintenance/core/services/reminder_calculator.dart';
import 'package:car_maintenance/features/maintenance/controllers/part_details_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_maintenance_repositories.dart';

void main() {
  late FakeMaintenanceRepositories repos;
  late PartDetailsController controller;

  final oil = testPart('oil', BuiltInCategories.oilFilter);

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

  setUp(() {
    repos = FakeMaintenanceRepositories();
    controller = PartDetailsController(
      partId: 'oil',
      selectedCar: repos,
      parts: repos,
      categories: repos,
      now: () => testToday,
    );
  });

  tearDown(() => controller.dispose());

  test('loads the part and its reminder', () async {
    expect(controller.isLoading, isTrue);
    expect(controller.notFound, isFalse);

    await load(parts: [testPart('other', BuiltInCategories.tyres), oil]);

    expect(controller.isLoading, isFalse);
    expect(controller.notFound, isFalse);
    expect(controller.part!.id, 'oil');
    expect(controller.reminder!.status, PartStatus.notYetDue);
    expect(controller.reminder!.kmLeft, 3000);
    expect(controller.reminder!.notifyAtKm, 54500);
    expect(controller.customCategoryName, isNull);
  });

  test('a part in a custom category gets the category name', () async {
    await load(
      categories: const [Category(id: 'c1', name: 'Battery')],
      parts: [oil.copyWith(category: 'c1')],
    );
    expect(controller.customCategoryName, 'Battery');
  });

  test('a new odometer reading updates the reminder', () async {
    await load(parts: [oil]);
    repos.emitCar(testCar(odometer: 55200));
    await flushStreams();
    expect(controller.reminder!.status, PartStatus.due);
    expect(controller.reminder!.textKind, ReminderTextKind.dueKm);
    expect(controller.reminder!.kmOver, 200);
  });

  test('an edited part updates', () async {
    await load(parts: [oil]);
    repos.emitParts('car1', [oil.copyWith(name: 'Synthetic oil')]);
    await flushStreams();
    expect(controller.part!.name, 'Synthetic oil');
  });

  test('a missing part is not found', () async {
    await load(parts: [testPart('other', BuiltInCategories.tyres)]);
    expect(controller.notFound, isTrue);
    expect(controller.part, isNull);
    expect(controller.reminder, isNull);
  });

  test('a part deleted while open becomes not found', () async {
    await load(parts: [oil]);
    expect(controller.notFound, isFalse);

    repos.emitParts('car1', []);
    await flushStreams();
    expect(controller.notFound, isTrue);
  });

  test('a stream error shows the error, not "not found"', () async {
    repos.emitCar(testCar());
    await flushStreams();
    repos.emitPartsError('car1');
    await flushStreams();
    expect(controller.hasError, isTrue);
    expect(controller.notFound, isFalse);
  });
}
