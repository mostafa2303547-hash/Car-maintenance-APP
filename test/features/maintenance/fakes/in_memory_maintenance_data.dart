// An in-memory car with parts and custom categories, for widget tests that
// add, edit and delete for real. Moved from lib/ (it was Sherif's stand-in
// for task 1.5) now that the real repositories exist.
import 'dart:async';

import 'package:car_maintenance/core/controllers/selected_car_controller.dart';
import 'package:car_maintenance/core/data/category_repository.dart';
import 'package:car_maintenance/core/data/part_repository.dart';
import 'package:car_maintenance/core/models/built_in_categories.dart';
import 'package:car_maintenance/core/models/car.dart';
import 'package:car_maintenance/core/models/category.dart';
import 'package:car_maintenance/core/models/part.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier;

class InMemoryMaintenanceData extends ChangeNotifier
    implements SelectedCarController, PartRepository, CategoryRepository {
  InMemoryMaintenanceData({
    this._car,
    List<Part> parts = const [],
    List<Category> categories = const [],
    this._now = DateTime.now,
  }) : _parts = [for (final part in parts) (_car?.id ?? '', part)],
       _categories = [
         for (final category in categories) (_car?.id ?? '', category),
       ];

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

  final Car? _car;

  /// The clock behind markPartChanged's "today".
  final DateTime Function() _now;

  /// Each part and category with its car's id.
  final List<(String, Part)> _parts;
  final List<(String, Category)> _categories;

  /// Adds [parts] and [categories] to car [carId], as if the user had.
  void seed(
    String carId, {
    List<Part> parts = const [],
    List<Category> categories = const [],
  }) {
    _parts.addAll([for (final part in parts) (carId, part)]);
    _categories.addAll([for (final c in categories) (carId, c)]);
    _changed();
  }

  /// Car [carId]'s parts right now.
  List<Part> partsOf(String carId) => [
    for (final (id, part) in _parts)
      if (id == carId) part,
  ];

  int _partIndex(String partId) =>
      _parts.indexWhere((entry) => entry.$2.id == partId);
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
  String? get uid => 'test-uid';

  @override
  List<Car> get cars => [?_car];

  @override
  Car? get selectedCar => _car;

  @override
  bool get isLoading => false;

  @override
  Object? get error => null;

  @override
  void select(String carId) {}

  @override
  Stream<List<Part>> watchParts(String carId) => _watch(
    () => [
      for (final (id, part) in _parts)
        if (id == carId) part,
    ]..sort((a, b) => a.name.compareTo(b.name)),
  );

  @override
  String addPart(String carId, Part part) {
    final id = _newId();
    _parts.add((carId, part.copyWith(id: id)));
    _changed();
    return id;
  }

  @override
  void updatePart(String carId, Part part) {
    final index = _partIndex(part.id);
    if (index == -1) return;
    _parts[index] = (_parts[index].$1, part);
    _changed();
  }

  @override
  void deletePart(String carId, String partId) {
    _parts.removeWhere((entry) => entry.$2.id == partId);
    _changed();
  }

  @override
  void markPartChanged(Car car, Part part) {
    final index = _partIndex(part.id);
    if (index == -1) return;
    final (carId, old) = _parts[index];
    _parts[index] = (
      carId,
      old.copyWith(
        lastChangeOdometer: car.currentOdometer,
        lastChangeDate: _now(),
      ),
    );
    _changed();
  }

  @override
  Stream<List<Category>> watchCategories(String carId) => _watch(
    () => [
      for (final (id, category) in _categories)
        if (id == carId) category,
    ]..sort((a, b) => a.name.compareTo(b.name)),
  );

  @override
  String addCategory(String carId, String name) {
    final id = _newId();
    _categories.add((carId, Category(id: id, name: name)));
    _changed();
    return id;
  }

  @override
  Future<void> renameCategory(
    String carId,
    Category category,
    String newName,
  ) async {
    final index = _categories.indexWhere((e) => e.$2.id == category.id);
    if (index == -1) return;
    // The real CategoryRepository also renames it in every shop's worksOn.
    _categories[index] = (
      _categories[index].$1,
      category.copyWith(name: newName),
    );
    _changed();
  }

  @override
  Future<void> deleteCategory(String carId, String categoryId) async {
    _categories.removeWhere((e) => e.$1 == carId && e.$2.id == categoryId);
    _parts.removeWhere((e) => e.$1 == carId && e.$2.category == categoryId);
    _changed();
  }
}
