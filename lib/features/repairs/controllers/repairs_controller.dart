import 'dart:async';

// Only ChangeNotifier: foundation.dart also has a `Category` (an annotation).
import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/data/category_repository.dart';
import '../../../core/data/repair_repository.dart';
import '../../../core/data/shop_repository.dart';
import '../../../core/models/car.dart';
import '../../../core/models/category.dart';
import '../../../core/models/repair.dart';
import '../../../core/models/shop.dart';
import '../../maintenance/controllers/reminders_controller.dart'
    show CategoryFilter;
import 'repair_filter.dart';
import 'spending_insights.dart';

/// The Repairs tab (task 5.3): the selected car's repairs, newest first,
/// with the totals, search, category chips and More filters.
///
/// Follows the app-wide [SelectedCarController]: choosing another car shows
/// that car's repairs. The filtering itself is [RepairFilter] (pure, unit
/// tested); this controller holds the data and the current filter.
class RepairsController extends ChangeNotifier {
  RepairsController({
    required this._selectedCar,
    required this._repairs,
    required this._categories,
    required ShopRepository shops,
    this._now = DateTime.now,
  }) {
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
  final DateTime Function() _now;

  StreamSubscription<List<Shop>>? _shopsSubscription;
  StreamSubscription<List<Repair>>? _repairsSubscription;
  StreamSubscription<List<Category>>? _categoriesSubscription;

  Car? _car;
  List<Repair>? _allRepairs;
  List<Category>? _customCategories;
  List<Shop>? _shops;
  var _hasError = false;
  var _filter = RepairFilter.none;

  bool get hasCar => _car != null;

  /// True until the selected car and, if there is one, its repairs, its
  /// custom categories and the user's shops have arrived.
  bool get isLoading =>
      !_hasError &&
      (_selectedCar.isLoading ||
          (_car != null &&
              (_allRepairs == null ||
                  _customCategories == null ||
                  _shops == null)));

  bool get hasError => _hasError;

  /// Every repair of the selected car, newest first.
  List<Repair> get allRepairs => _allRepairs ?? const [];

  /// The user's shops, sorted by name: for the shop filter.
  List<Shop> get shops => _shops ?? const [];

  RepairFilter get filter => _filter;

  /// Shop id to name. A repair whose shop was deleted finds no name.
  Map<String, String> get shopNames => {
    for (final shop in shops) shop.id: shop.name,
  };

  /// The repairs that match the search and every filter, newest first.
  List<Repair> get repairs => _filter.apply(allRepairs, shopNames);

  /// Totals of the repairs shown, so they always agree with the list.
  RepairTotals get totals => RepairTotals.of(repairs, _now());

  /// Spending by month, category and shop of the repairs shown (task 5.5),
  /// so every chart's total equals the list total.
  SpendingInsights get insights =>
      SpendingInsights.of(repairs, shopNames.keys.toSet());

  /// The name of the repair's shop, or null when it has none or the shop
  /// was deleted.
  String? shopNameOf(Repair repair) => shopNames[repair.shopId];

  /// The user's name of custom category [key]; null for a built-in key or
  /// `other`.
  String? customNameOf(String key) {
    for (final category in _customCategories ?? const <Category>[]) {
      if (category.id == key) return category.name;
    }
    return null;
  }

  /// One chip per category that has matching repairs, with its count.
  List<CategoryFilter> get categoryFilters => [
    for (final MapEntry(:key, :value)
        in _filter.categoryCounts(allRepairs, shopNames).entries)
      CategoryFilter(key: key, customName: customNameOf(key), count: value),
  ];

  /// The "All" chip's count: matching repairs of every category.
  int get allCount => _filter.countWithoutCategory(allRepairs, shopNames);

  void updateQuery(String query) =>
      _set(() => _filter = _filter.copyWith(query: query));

  /// Null shows every category.
  void selectCategory(String? category) =>
      _set(() => _filter = _filter.copyWith(category: () => category));

  /// Sets the More filters (date range, cost range, shop) at once, from the
  /// More filters sheet. The search and the category chip stay.
  void applyMoreFilters({
    DateTime? from,
    DateTime? to,
    double? minCost,
    double? maxCost,
    String? shopId,
  }) => _set(
    () => _filter = _filter.copyWith(
      from: () => from,
      to: () => to,
      minCost: () => minCost,
      maxCost: () => maxCost,
      shopId: () => shopId,
    ),
  );

  /// Clears the search, the category and the More filters.
  void clearFilters() => _set(() => _filter = RepairFilter.none);

  void _onSelectedCar() {
    if (_selectedCar.error != null) {
      _onError(_selectedCar.error!, StackTrace.empty);
      return;
    }
    final car = _selectedCar.selectedCar;
    if (car?.id != _car?.id) {
      // Another car: its repairs and categories, and no category chip that
      // only the old car had.
      _repairsSubscription?.cancel();
      _categoriesSubscription?.cancel();
      _repairsSubscription = null;
      _categoriesSubscription = null;
      _allRepairs = null;
      _customCategories = null;
      _filter = _filter.copyWith(category: () => null);
      if (car != null) {
        _repairsSubscription = _repairs
            .watchRepairs(car.id)
            .listen(
              (list) => _set(() => _allRepairs = list),
              onError: _onError,
            );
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

  void _set(void Function() change) {
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    _selectedCar.removeListener(_onSelectedCar);
    _shopsSubscription?.cancel();
    _repairsSubscription?.cancel();
    _categoriesSubscription?.cancel();
    super.dispose();
  }
}
