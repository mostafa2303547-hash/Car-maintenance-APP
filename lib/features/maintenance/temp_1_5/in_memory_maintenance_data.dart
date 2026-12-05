// TODO(1.5): temporary stand-in, delete when task 1.5 is merged
//
// DEV ONLY: an in-memory car with sample parts, so the Maintenance screens
// can be seen on the emulator before task 1.5. The real app never creates
// parts or car data.
import 'dart:async';

import '../../../core/models/built_in_categories.dart';
import '../../../core/models/car.dart';
import '../../../core/models/category.dart';
import '../../../core/models/part.dart';
import 'temp_repositories.dart';

class InMemoryMaintenanceData
    implements TempSelectedCar, TempPartRepository, TempCategoryRepository {
  InMemoryMaintenanceData({
    this._car,
    List<Part> parts = const [],
    List<Category> categories = const [],
    this._now = DateTime.now,
  }) : _parts = [...parts],
       _categories = [...categories];

  /// One car at 52,000 km, 400 km/week, with sample parts: Oil & Filter is
  /// red (one red, one green part), Braking System green, Suspension orange
  /// (time limit), a custom "Gearbox" category and three empty categories.
  factory InMemoryMaintenanceData.sample({DateTime? now}) {
    final today = now ?? DateTime.now();
    DateTime daysAgo(int days) =>
        DateTime(today.year, today.month, today.day - days);
    return InMemoryMaintenanceData(
      car: Car(
        id: 'sample-car',
        name: 'Corolla',
        currentOdometer: 52000,
        lastReadingDate: today,
        weeklyKm: 400,
        createdAt: daysAgo(400),
      ),
      parts: [
        Part(
          id: 'sample-oil',
          name: 'Engine oil',
          category: BuiltInCategories.oilFilter,
          intervalKm: 5000,
          lastChangeOdometer: 46500,
          lastChangeDate: daysAgo(150),
        ),
        Part(
          id: 'sample-oil-filter',
          name: 'Oil filter',
          category: BuiltInCategories.oilFilter,
          intervalKm: 10000,
          intervalMonths: 12,
          lastChangeOdometer: 46500,
          lastChangeDate: daysAgo(150),
        ),
        Part(
          id: 'sample-brake-pads',
          name: 'Front brake pads',
          category: BuiltInCategories.brakes,
          intervalKm: 30000,
          lastChangeOdometer: 40000,
          lastChangeDate: daysAgo(200),
        ),
        Part(
          id: 'sample-shocks',
          name: 'Shock absorbers',
          category: BuiltInCategories.suspension,
          intervalMonths: 24,
          lastChangeOdometer: 30000,
          lastChangeDate: daysAgo(700),
        ),
      ],
      categories: const [Category(id: 'sample-gearbox', name: 'Gearbox')],
    );
  }

  /// The one copy every maintenance screen shares while 1.5 is missing.
  static final instance = InMemoryMaintenanceData.sample();

  final Car? _car;

  /// The clock behind markPartChanged's "today".
  final DateTime Function() _now;
  final List<Part> _parts;
  final List<Category> _categories;
  final _changes = StreamController<void>.broadcast();
  var _nextId = 0;

  String _newId() => 'local-${_nextId++}';

  /// The current value at once, then again after every change.
  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    yield* _changes.stream.map((_) => read());
  }

  void _changed() => _changes.add(null);

  @override
  Stream<Car?> watchSelectedCar() => _watch(() => _car);

  @override
  Stream<List<Part>> watchParts(String carId) => _watch(
    () => [
      for (final part in _parts)
        if (carId == _car?.id) part,
    ]..sort((a, b) => a.name.compareTo(b.name)),
  );

  @override
  String addPart(String carId, Part part) {
    final id = _newId();
    _parts.add(part.copyWith(id: id));
    _changed();
    return id;
  }

  @override
  void updatePart(String carId, Part part) {
    final index = _parts.indexWhere((p) => p.id == part.id);
    if (index == -1) return;
    _parts[index] = part;
    _changed();
  }

  @override
  void deletePart(String carId, String partId) {
    _parts.removeWhere((p) => p.id == partId);
    _changed();
  }

  @override
  void markPartChanged(Car car, Part part) {
    final index = _parts.indexWhere((p) => p.id == part.id);
    if (index == -1) return;
    _parts[index] = _parts[index].copyWith(
      lastChangeOdometer: car.currentOdometer,
      lastChangeDate: _now(),
    );
    _changed();
  }

  @override
  Stream<List<Category>> watchCategories(String carId) => _watch(
    () => [
      for (final category in _categories)
        if (carId == _car?.id) category,
    ]..sort((a, b) => a.name.compareTo(b.name)),
  );

  @override
  String addCategory(String carId, String name) {
    final id = _newId();
    _categories.add(Category(id: id, name: name));
    _changed();
    return id;
  }

  @override
  Future<void> renameCategory(
    String carId,
    Category category,
    String newName,
  ) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index == -1) return;
    // TODO(1.5): the real CategoryRepository also renames the category in
    // every shop's worksOn, in the same batch. There are no shops here.
    _categories[index] = category.copyWith(name: newName);
    _changed();
  }

  @override
  Future<void> deleteCategory(String carId, String categoryId) async {
    _categories.removeWhere((c) => c.id == categoryId);
    _parts.removeWhere((p) => p.category == categoryId);
    _changed();
  }
}
