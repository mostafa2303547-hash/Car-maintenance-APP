import 'dart:async';

import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:car_maintenance/features/maintenance/temp_1_5/temp_repositories.dart';

/// A stream like a Firestore snapshot listener: a new listener gets the
/// latest value at once, then every new one.
class _Snapshots<T> {
  final _controller = StreamController<T>.broadcast();
  late T _latest;
  var _hasValue = false;

  Stream<T> get stream async* {
    if (_hasValue) yield _latest;
    yield* _controller.stream;
  }

  void add(T value) {
    _latest = value;
    _hasValue = true;
    _controller.add(value);
  }

  void addError(Object error) => _controller.addError(error);

  bool get hasListener => _controller.hasListener;
}

/// Stream fakes for the maintenance controllers. Nothing is sent until a
/// test calls an `emit...` method; later listeners then get the latest
/// value, like Firestore. Writes are recorded, not applied.
class FakeMaintenanceRepositories
    implements TempSelectedCar, TempPartRepository, TempCategoryRepository {
  final _car = _Snapshots<Car?>();
  final _parts = <String, _Snapshots<List<Part>>>{};
  final _categories = <String, _Snapshots<List<Category>>>{};

  final addedParts = <(String carId, Part part)>[];
  final updatedParts = <(String carId, Part part)>[];
  final deletedParts = <(String carId, String partId)>[];
  final markedChanged = <(Car car, Part part)>[];
  final addedCategories = <(String carId, String name)>[];
  final renamedCategories = <(String carId, Category category, String name)>[];
  final deletedCategories = <(String carId, String categoryId)>[];

  _Snapshots<List<Part>> _partsOf(String carId) =>
      _parts.putIfAbsent(carId, _Snapshots<List<Part>>.new);

  _Snapshots<List<Category>> _categoriesOf(String carId) =>
      _categories.putIfAbsent(carId, _Snapshots<List<Category>>.new);

  void emitCar(Car? car) => _car.add(car);
  void emitCarError() => _car.addError(StateError('car stream failed'));
  void emitParts(String carId, List<Part> parts) => _partsOf(carId).add(parts);
  void emitPartsError(String carId) =>
      _partsOf(carId).addError(StateError('parts stream failed'));
  void emitCategories(String carId, List<Category> categories) =>
      _categoriesOf(carId).add(categories);

  bool get carHasListener => _car.hasListener;
  bool partsHaveListener(String carId) => _parts[carId]?.hasListener ?? false;
  bool categoriesHaveListener(String carId) =>
      _categories[carId]?.hasListener ?? false;

  @override
  Stream<Car?> watchSelectedCar() => _car.stream;

  @override
  Stream<List<Part>> watchParts(String carId) => _partsOf(carId).stream;

  @override
  Stream<List<Category>> watchCategories(String carId) =>
      _categoriesOf(carId).stream;

  @override
  String addPart(String carId, Part part) {
    addedParts.add((carId, part));
    return 'new-part-${addedParts.length}';
  }

  @override
  void updatePart(String carId, Part part) => updatedParts.add((carId, part));

  @override
  void deletePart(String carId, String partId) =>
      deletedParts.add((carId, partId));

  @override
  void markPartChanged(Car car, Part part) => markedChanged.add((car, part));

  @override
  String addCategory(String carId, String name) {
    addedCategories.add((carId, name));
    return 'new-category-${addedCategories.length}';
  }

  @override
  Future<void> renameCategory(
    String carId,
    Category category,
    String newName,
  ) async => renamedCategories.add((carId, category, newName));

  @override
  Future<void> deleteCategory(String carId, String categoryId) async =>
      deletedCategories.add((carId, categoryId));
}

/// Lets stream events reach their listeners.
Future<void> flushStreams() => Future<void>.delayed(Duration.zero);

/// Test data. Today is 1 Jun 2026.
final testToday = DateTime(2026, 6, 1);

Car testCar({String id = 'car1', int odometer = 52000, int? weeklyKm = 400}) {
  return Car(
    id: id,
    name: 'Car $id',
    currentOdometer: odometer,
    lastReadingDate: testToday,
    weeklyKm: weeklyKm,
    createdAt: DateTime(2025, 1, 1),
  );
}

/// Defaults: interval 5,000 km, last change at 50,000 km. On [testCar]
/// that is green with 3,000 km left; `lastChange: 46000` is red.
Part testPart(
  String id,
  String category, {
  int? intervalKm = 5000,
  int? intervalMonths,
  int lastChange = 50000,
  DateTime? lastChangeDate,
}) {
  return Part(
    id: id,
    name: 'Part $id',
    category: category,
    intervalKm: intervalKm,
    intervalMonths: intervalMonths,
    lastChangeOdometer: lastChange,
    lastChangeDate: lastChangeDate ?? DateTime(2026, 1, 1),
  );
}
