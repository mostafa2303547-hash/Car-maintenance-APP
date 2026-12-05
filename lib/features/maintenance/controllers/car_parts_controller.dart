import 'dart:async';

// Only these: foundation.dart also has a `Category` (an annotation).
import 'package:flutter/foundation.dart'
    show ChangeNotifier, immutable, protected;

import '../../../core/models/built_in_categories.dart';
import '../../../core/models/car.dart';
import '../../../core/models/category.dart';
import '../../../core/models/part.dart';
import '../../../core/services/reminder_calculator.dart';
import '../temp_1_5/part_reminder.dart';
import '../temp_1_5/temp_repositories.dart';

/// A part with its reminder.
@immutable
class PartReminder {
  const PartReminder(this.part, this.reminder);

  final Part part;
  final Reminder reminder;
}

/// What every maintenance screen shares: listens to the selected car and,
/// through it, to that car's parts and custom categories, and works out each
/// part's reminder. Subclasses build their screen state in [onDataChanged].
abstract class CarPartsController extends ChangeNotifier {
  // TODO(1.5): take SelectedCarController, PartRepository and
  // CategoryRepository instead of the temp_1_5 stand-ins.
  CarPartsController({
    required TempSelectedCar selectedCar,
    required TempPartRepository parts,
    required TempCategoryRepository categories,
    this.calculator = const ReminderCalculator(),
    this._now = DateTime.now,
  }) : partRepository = parts,
       categoryRepository = categories {
    _carSubscription = selectedCar.watchSelectedCar().listen(
      _onCar,
      onError: _onError,
    );
  }

  @protected
  final TempPartRepository partRepository;
  @protected
  final TempCategoryRepository categoryRepository;
  @protected
  final ReminderCalculator calculator;
  final DateTime Function() _now;

  late final StreamSubscription<Car?> _carSubscription;
  StreamSubscription<List<Part>>? _partsSubscription;
  StreamSubscription<List<Category>>? _categoriesSubscription;

  var _carLoaded = false;
  Car? _car;
  List<Part>? _parts;
  List<Category>? _categories;
  var _hasError = false;
  List<PartReminder> _partReminders = const [];

  /// True until the selected car and, if there is one, its parts and
  /// categories have arrived.
  bool get isLoading =>
      !_hasError &&
      (!_carLoaded ||
          (_car != null && (_parts == null || _categories == null)));

  bool get hasError => _hasError;
  Car? get car => _car;
  bool get hasCar => _car != null;

  /// True when the car, its parts and its categories have all arrived.
  @protected
  bool get isReady => _car != null && _parts != null && _categories != null;

  /// The car's custom categories, sorted by name.
  List<Category> get customCategories => _categories ?? const [];

  /// Every part of a known category (built-in or custom) that has an
  /// interval, with its reminder. Empty until [isReady].
  List<PartReminder> get partReminders => _partReminders;

  /// The user's name of custom category [key]; null for a built-in key or an
  /// unknown id.
  String? customNameOf(String key) {
    for (final category in customCategories) {
      if (category.id == key) return category.name;
    }
    return null;
  }

  /// How many parts category [categoryKey] holds: every part, also one the
  /// grid leaves out, the same set deleting the category deletes.
  int partCountOf(String categoryKey) => [
    for (final part in _parts ?? const <Part>[])
      if (part.category == categoryKey) part,
  ].length;

  /// Today, from the injected clock.
  @protected
  DateTime today() => _now();

  /// Rebuild the subclass's state from the fields above. Called before every
  /// notifyListeners().
  @protected
  void onDataChanged();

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
        _partsSubscription = partRepository
            .watchParts(car.id)
            .listen(_onParts, onError: _onError);
        _categoriesSubscription = categoryRepository
            .watchCategories(car.id)
            .listen(_onCategories, onError: _onError);
      }
    }
    _update();
  }

  void _onParts(List<Part> parts) {
    _parts = parts;
    _update();
  }

  void _onCategories(List<Category> categories) {
    _categories = categories;
    _update();
  }

  void _onError(Object error, StackTrace stackTrace) {
    _hasError = true;
    _update();
  }

  void _update() {
    final car = _car;
    final parts = _parts;
    final categories = _categories;
    if (car == null || parts == null || categories == null) {
      _partReminders = const [];
    } else {
      final known = {
        ...BuiltInCategories.all,
        for (final category in categories) category.id,
      };
      final day = today();
      // Parts whose category no longer exists are left out.
      _partReminders = [
        for (final part in parts)
          if (known.contains(part.category) && hasInterval(part))
            PartReminder(part, reminderForPart(calculator, part, car, day)),
      ];
    }
    onDataChanged();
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
