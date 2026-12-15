import 'dart:async';

// Only ChangeNotifier: foundation.dart also has a `Category` (an annotation).
import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/data/category_repository.dart';
import '../../../core/data/repair_repository.dart';
import '../../../core/data/shop_repository.dart';
import '../../../core/models/built_in_categories.dart';
import '../../../core/models/car.dart';
import '../../../core/models/category.dart';
import '../../../core/models/repair.dart';
import '../../../core/models/shop.dart';

/// Why a repair form field is not accepted. The view turns it into text.
enum RepairFormError {
  titleEmpty,
  categoryMissing,
  dateMissing,
  odometerMissing,

  /// Not a whole number of km.
  odometerInvalid,
  costMissing,

  /// Not an amount such as 250 or 1250.50.
  costInvalid,
}

/// The Add repair and Edit repair form (task 5.2), saved under the selected
/// car: title, category, optional shop, date, odometer, cost in EGP and
/// notes.
///
/// Saving a repair never changes a part or the car's odometer. When adding,
/// only the date is pre-filled, with today (most repairs are logged the day
/// they are done); everything else the user enters.
///
/// The view keeps the text fields and reports every change with the
/// `update...` methods; errors show after the first [save].
class RepairFormController extends ChangeNotifier {
  RepairFormController({
    required this._selectedCar,
    required this._repairs,
    required this._categories,
    required ShopRepository shops,
    Repair? repair,
    DateTime Function()? now,
  }) : _repair = repair,
       _title = repair?.title ?? '',
       _category = repair?.category,
       _shopId = repair?.shopId,
       _date = repair?.date ?? _dateOnly((now ?? DateTime.now)()),
       _odometerText = repair?.odometer.toString() ?? '',
       _costText = repair == null ? '' : _costToText(repair.costEgp),
       _notes = repair?.notes ?? '' {
    _shopsSubscription = shops.watchShops().listen(
      (shops) => _set(() => _shops = shops),
      onError: _onError,
    );
    _selectedCar.addListener(_onSelectedCar);
    _onSelectedCar();
  }

  final SelectedCarController _selectedCar;
  final RepairRepository _repairs;
  final CategoryRepository _categories;

  /// The repair being edited; null when adding.
  final Repair? _repair;

  String _title;
  String? _category;
  String? _shopId;
  DateTime? _date;
  String _odometerText;
  String _costText;
  String _notes;

  StreamSubscription<List<Shop>>? _shopsSubscription;
  StreamSubscription<List<Category>>? _categoriesSubscription;
  Car? _car;
  List<Category>? _customCategories;
  List<Shop>? _shops;
  var _hasError = false;
  var _submitted = false;
  var _done = false;

  bool get isEditing => _repair != null;

  /// The repair being edited; null when adding.
  Repair? get repair => _repair;

  /// The selected car the repair belongs to; null when the user has none.
  Car? get car => _car;
  bool get hasCar => _car != null;

  /// True until the selected car, its custom categories and the user's
  /// shops have arrived.
  bool get isLoading =>
      !_hasError &&
      (_selectedCar.isLoading ||
          _shops == null ||
          (_car != null && _customCategories == null));

  bool get hasError => _hasError;

  // Current values. The view fills its text fields from them once.
  String get title => _title;
  DateTime? get date => _date;
  String get odometerText => _odometerText;
  String get costText => _costText;
  String get notes => _notes;

  /// The car's custom categories, sorted by name.
  List<Category> get customCategories => _customCategories ?? const [];

  /// The categories to choose from: the 6 built-in ones, the car's custom
  /// categories, then Other.
  List<String> get categoryKeys => [
    ...BuiltInCategories.all,
    for (final category in customCategories) category.id,
    BuiltInCategories.other,
  ];

  /// The chosen category, or null when it is not one of [categoryKeys] (for
  /// example a custom category that was deleted): then it must be chosen
  /// again.
  String? get category {
    final category = _category;
    return category != null && categoryKeys.contains(category)
        ? category
        : null;
  }

  /// The user's name of custom category [key]; null for a built-in key.
  String? customNameOf(String key) {
    for (final category in customCategories) {
      if (category.id == key) return category.name;
    }
    return null;
  }

  /// The user's shops, sorted by name.
  List<Shop> get shops => _shops ?? const [];

  /// The chosen shop, or null for none. A repair whose shop was deleted
  /// shows no shop: the field is empty.
  Shop? get shop {
    final id = _shopId;
    if (id == null) return null;
    for (final shop in shops) {
      if (shop.id == id) return shop;
    }
    return null;
  }

  void updateTitle(String value) => _set(() => _title = value);
  void selectCategory(String key) => _set(() => _category = key);

  /// Null clears the shop (a repair can be saved with no shop).
  void selectShop(String? shopId) => _set(() => _shopId = shopId);
  void updateDate(DateTime value) => _set(() => _date = value);
  void updateOdometer(String value) => _set(() => _odometerText = value);
  void updateCost(String value) => _set(() => _costText = value);
  void updateNotes(String value) => _set(() => _notes = value);

  // Each error is null until the first save, then follows the values.
  RepairFormError? get titleError => _shown(_titleError());
  RepairFormError? get categoryError => _shown(_categoryError());
  RepairFormError? get dateError => _shown(_dateError());
  RepairFormError? get odometerError => _shown(_odometerError());
  RepairFormError? get costError => _shown(_costError());

  /// Checks every field, then adds or updates the repair under the selected
  /// car. Returns false, and shows the errors, when a value is wrong or the
  /// data has not loaded.
  bool save() {
    final car = _car;
    if (_done || isLoading || car == null) return false;
    _submitted = true;
    final hasErrors = [
      _titleError(),
      _categoryError(),
      _dateError(),
      _odometerError(),
      _costError(),
    ].any((error) => error != null);
    if (hasErrors) {
      notifyListeners();
      return false;
    }

    final repair = Repair(
      id: _repair?.id ?? '',
      title: _title.trim(),
      category: category!,
      // A deleted shop is saved as no shop, as the form shows it.
      shopId: shop?.id,
      date: _date!,
      odometer: parseWholeNumber(_odometerText)!,
      costEgp: parseCost(_costText)!,
      notes: _notes.trim(),
    );
    if (isEditing) {
      _repairs.updateRepair(car.id, repair);
    } else {
      _repairs.addRepair(car.id, repair);
    }
    _done = true;
    return true;
  }

  /// Deletes the repair being edited. Returns false when adding.
  bool delete() {
    final repair = _repair;
    final car = _car;
    if (_done || repair == null || car == null) return false;
    _repairs.deleteRepair(car.id, repair.id);
    _done = true;
    return true;
  }

  /// [text] as a whole number, or null. Accepts Arabic-Indic digits.
  static int? parseWholeNumber(String text) {
    final western = _westernDigits(text.trim());
    if (!RegExp(r'^\d+$').hasMatch(western)) return null;
    return int.tryParse(western);
  }

  /// [text] as an EGP amount with up to 2 decimals, or null. Accepts
  /// Arabic-Indic digits and `.`, `,` or the Arabic `٫` as the decimal
  /// separator: `250`, `1250.5`, `١٢٥٠٫٥٠`.
  static double? parseCost(String text) {
    final western = _westernDigits(text.trim()).replaceAll(RegExp('[,٫]'), '.');
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(western)) return null;
    return double.tryParse(western);
  }

  /// Arabic-Indic digits (٠-٩ and ۰-۹), which some Arabic keyboards type,
  /// as Western digits.
  static String _westernDigits(String text) {
    return text.replaceAllMapped(RegExp('[٠-٩۰-۹]'), (match) {
      final code = match[0]!.codeUnitAt(0);
      final zero = code >= 0x06F0 ? 0x06F0 : 0x0660;
      return String.fromCharCode(0x30 + code - zero);
    });
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// A saved cost as the form shows it: `250` or `1250.5`.
  static String _costToText(double cost) =>
      cost == cost.roundToDouble() ? cost.toInt().toString() : '$cost';

  void _onSelectedCar() {
    if (_selectedCar.error != null) {
      _onError(_selectedCar.error!, StackTrace.empty);
      return;
    }
    final car = _selectedCar.selectedCar;
    if (car?.id != _car?.id) {
      // Another car: listen to its custom categories instead.
      _categoriesSubscription?.cancel();
      _categoriesSubscription = null;
      _customCategories = null;
      if (car != null) {
        _categoriesSubscription = _categories
            .watchCategories(car.id)
            .listen(
              (list) => _set(() => _customCategories = list),
              onError: _onError,
            );
      }
    }
    _set(() => _car = car);
  }

  void _onError(Object error, StackTrace stackTrace) {
    _set(() => _hasError = true);
  }

  RepairFormError? _shown(RepairFormError? error) => _submitted ? error : null;

  RepairFormError? _titleError() =>
      _title.trim().isEmpty ? RepairFormError.titleEmpty : null;

  RepairFormError? _categoryError() =>
      category == null ? RepairFormError.categoryMissing : null;

  RepairFormError? _dateError() =>
      _date == null ? RepairFormError.dateMissing : null;

  RepairFormError? _odometerError() {
    if (_odometerText.trim().isEmpty) return RepairFormError.odometerMissing;
    return parseWholeNumber(_odometerText) == null
        ? RepairFormError.odometerInvalid
        : null;
  }

  RepairFormError? _costError() {
    if (_costText.trim().isEmpty) return RepairFormError.costMissing;
    return parseCost(_costText) == null ? RepairFormError.costInvalid : null;
  }

  void _set(void Function() change) {
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    _selectedCar.removeListener(_onSelectedCar);
    _shopsSubscription?.cancel();
    _categoriesSubscription?.cancel();
    super.dispose();
  }
}
