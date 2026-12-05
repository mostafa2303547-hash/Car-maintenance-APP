import 'dart:async';

// Only these two: foundation.dart also has a `Category` (an annotation).
import 'package:flutter/foundation.dart' show ChangeNotifier, immutable;

import '../../../core/models/built_in_categories.dart';
import '../../../core/models/car.dart';
import '../../../core/models/category.dart';
import '../../../core/models/part.dart';
import '../../../core/models/part_status.dart';
import '../../../core/services/reminder_calculator.dart';
import '../temp_1_5/part_reminder.dart';
import '../temp_1_5/temp_repositories.dart';

/// One card of the category grid.
@immutable
class CategoryTile {
  const CategoryTile({
    required this.key,
    this.customName,
    required this.status,
    required this.partCount,
    this.worstPart,
    this.worstReminder,
  });

  /// A BuiltInCategories key or a custom category id.
  final String key;

  /// The user's own name of a custom category; null for a built-in one
  /// (its name comes from the ARB files).
  final String? customName;
  bool get isBuiltIn => customName == null;

  /// The worst part's status; [PartStatus.noParts] when the category is
  /// empty.
  final PartStatus status;
  final int partCount;

  /// The most urgent part and its reminder; null when the category is empty.
  final Part? worstPart;
  final Reminder? worstReminder;
}

/// The category grid on the Maintenance tab ("Vehicle status"): the 6
/// built-in categories, then the selected car's custom categories, each with
/// its worst part's status and reminder.
class CategoriesController extends ChangeNotifier {
  // TODO(1.5): take SelectedCarController, PartRepository and
  // CategoryRepository instead of the temp_1_5 stand-ins.
  CategoriesController({
    required TempSelectedCar selectedCar,
    required TempPartRepository parts,
    required TempCategoryRepository categories,
    this._calculator = const ReminderCalculator(),
    this._now = DateTime.now,
  }) : _partRepository = parts,
       _categoryRepository = categories {
    _carSubscription = selectedCar.watchSelectedCar().listen(
      _onCar,
      onError: _onError,
    );
  }

  final TempPartRepository _partRepository;
  final TempCategoryRepository _categoryRepository;
  final ReminderCalculator _calculator;
  final DateTime Function() _now;

  late final StreamSubscription<Car?> _carSubscription;
  StreamSubscription<List<Part>>? _partsSubscription;
  StreamSubscription<List<Category>>? _categoriesSubscription;

  var _carLoaded = false;
  Car? _car;
  List<Part>? _parts;
  List<Category>? _categories;
  var _hasError = false;
  List<CategoryTile> _tiles = const [];

  /// True until the selected car and, if there is one, its parts and
  /// categories have arrived.
  bool get isLoading =>
      !_hasError &&
      (!_carLoaded ||
          (_car != null && (_parts == null || _categories == null)));

  bool get hasError => _hasError;
  Car? get car => _car;
  bool get hasCar => _car != null;

  /// Built-in categories in BuiltInCategories.all order, then the custom
  /// ones by name. Empty while loading or without a car.
  List<CategoryTile> get tiles => _tiles;

  void _onCar(Car? car) {
    _carLoaded = true;
    final carChanged = car?.id != _car?.id;
    _car = car;
    if (carChanged) {
      // Another car: drop the old car's data and listen to the new car's.
      _partsSubscription?.cancel();
      _categoriesSubscription?.cancel();
      _partsSubscription = null;
      _categoriesSubscription = null;
      _parts = null;
      _categories = null;
      if (car != null) {
        _partsSubscription = _partRepository
            .watchParts(car.id)
            .listen(_onParts, onError: _onError);
        _categoriesSubscription = _categoryRepository
            .watchCategories(car.id)
            .listen(_onCategories, onError: _onError);
      }
    }
    _rebuild();
  }

  void _onParts(List<Part> parts) {
    _parts = parts;
    _rebuild();
  }

  void _onCategories(List<Category> categories) {
    _categories = categories;
    _rebuild();
  }

  void _onError(Object error, StackTrace stackTrace) {
    _hasError = true;
    notifyListeners();
  }

  void _rebuild() {
    final car = _car;
    final parts = _parts;
    final categories = _categories;
    if (car == null || parts == null || categories == null) {
      _tiles = const [];
      notifyListeners();
      return;
    }

    final today = _now();
    final byCategory = <String, List<(Part, Reminder)>>{};
    for (final part in parts.where(hasInterval)) {
      byCategory.putIfAbsent(part.category, () => []).add((
        part,
        reminderForPart(_calculator, part, car, today),
      ));
    }

    CategoryTile tile(String key, {String? customName}) {
      final sorted = _calculator.sortByUrgency(
        byCategory[key] ?? const <(Part, Reminder)>[],
        (entry) => entry.$2,
      );
      final worst = sorted.isEmpty ? null : sorted.first;
      return CategoryTile(
        key: key,
        customName: customName,
        status: _calculator.categoryStatus([
          for (final entry in sorted) entry.$2.status,
        ]),
        partCount: sorted.length,
        worstPart: worst?.$1,
        worstReminder: worst?.$2,
      );
    }

    // Parts whose category no longer exists are not shown.
    _tiles = [
      for (final key in BuiltInCategories.all) tile(key),
      for (final category in categories)
        tile(category.id, customName: category.name),
    ];
    notifyListeners();
  }

  @override
  void dispose() {
    _carSubscription.cancel();
    _partsSubscription?.cancel();
    _categoriesSubscription?.cancel();
    super.dispose();
  }
}
