import 'dart:async';

// Only ChangeNotifier: foundation.dart also has a `Category` (an annotation).
import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../../../core/data/car_repository.dart';
import '../../../core/data/category_repository.dart';
import '../../../core/data/shop_repository.dart';
import '../../../core/models/built_in_categories.dart';
import '../../../core/models/car.dart';
import '../../../core/models/category.dart';
import '../../../core/models/shop.dart';

/// Why a shop form field is not accepted. The view turns it into text.
enum ShopFormError { nameEmpty, mapsUrlInvalid }

/// The Add shop and Edit shop form (task 5.1).
///
/// "What does this shop work on?" offers the 6 built-in categories plus the
/// custom categories of all the user's cars. Shops store a custom category
/// by its name, not its id (see [Shop.worksOn]), so the same name on two
/// cars is one tick box.
///
/// The view keeps the text fields and reports every change with the
/// `update...` methods; errors show after the first [save].
class ShopFormController extends ChangeNotifier {
  ShopFormController({
    required this._shops,
    required CarRepository cars,
    required this._categories,
    Shop? shop,
  }) : _shop = shop,
       _name = shop?.name ?? '',
       _mapsUrl = shop?.mapsUrl ?? '',
       _worksOn = {...?shop?.worksOn} {
    _carsSubscription = cars.watchCars().listen(_onCars, onError: _onError);
  }

  final ShopRepository _shops;
  final CategoryRepository _categories;

  /// The shop being edited; null when adding.
  final Shop? _shop;

  String _name;
  String _mapsUrl;
  final Set<String> _worksOn;

  StreamSubscription<List<Car>>? _carsSubscription;

  /// One subscription per car, to its custom categories.
  final Map<String, StreamSubscription<List<Category>>> _categorySubs = {};

  /// Custom categories per car id; null until that car's list has arrived.
  final Map<String, List<Category>?> _customByCar = {};
  var _carsLoaded = false;
  var _hasError = false;
  var _submitted = false;
  var _done = false;

  bool get isEditing => _shop != null;

  /// The shop being edited; null when adding.
  Shop? get shop => _shop;

  /// True until the cars and every car's custom categories have arrived.
  /// Only the tick boxes wait for this: name and link can be typed at once.
  bool get isLoading =>
      !_hasError &&
      (!_carsLoaded || _customByCar.values.any((list) => list == null));

  /// The custom categories could not be loaded. The shop can still be saved
  /// with the built-in categories.
  bool get hasError => _hasError;

  // Current values. The view fills its text fields from them once.
  String get name => _name;
  String get mapsUrl => _mapsUrl;

  /// Custom category names from all the user's cars, without duplicates,
  /// sorted.
  List<String> get customCategoryNames {
    final names = <String>{
      for (final list in _customByCar.values)
        for (final category in list ?? const <Category>[]) category.name,
    };
    return names.toList()..sort();
  }

  /// The tick boxes, in order: the 6 built-in keys, the custom category
  /// names, then anything the shop already has that is no longer a category
  /// (a deleted custom category), so editing never drops it silently and the
  /// user can untick it.
  List<String> get worksOnOptions {
    final options = [...BuiltInCategories.all, ...customCategoryNames];
    return [
      ...options,
      for (final value in _worksOn)
        if (!options.contains(value)) value,
    ];
  }

  bool isWorksOn(String option) => _worksOn.contains(option);

  void updateName(String value) => _set(() => _name = value);
  void updateMapsUrl(String value) => _set(() => _mapsUrl = value);

  void toggleWorksOn(String option) => _set(() {
    if (!_worksOn.remove(option)) _worksOn.add(option);
  });

  // Each error is null until the first save, then follows the values.
  ShopFormError? get nameError => _submitted ? _nameError() : null;
  ShopFormError? get mapsUrlError => _submitted ? _mapsUrlError() : null;

  /// Checks the fields, then adds or updates the shop. Returns false, and
  /// shows the errors, when a value is wrong.
  bool save() {
    if (_done) return false;
    _submitted = true;
    if (_nameError() != null || _mapsUrlError() != null) {
      notifyListeners();
      return false;
    }
    final link = _mapsUrl.trim();
    final shop = Shop(
      id: _shop?.id ?? '',
      name: _name.trim(),
      mapsUrl: link.isEmpty ? null : link,
      // Saved in the order the tick boxes show.
      worksOn: [
        for (final option in worksOnOptions)
          if (_worksOn.contains(option)) option,
      ],
    );
    if (isEditing) {
      _shops.updateShop(shop);
    } else {
      _shops.addShop(shop);
    }
    _done = true;
    return true;
  }

  /// Deletes the shop being edited. Its repairs are not changed: they keep
  /// the shop id and simply show no shop name. Returns false when adding.
  bool delete() {
    final shop = _shop;
    if (_done || shop == null) return false;
    _shops.deleteShop(shop.id);
    _done = true;
    return true;
  }

  /// True for a full web link such as `https://maps.app.goo.gl/abc`.
  static bool isValidLink(String text) {
    final value = text.trim();
    if (value.isEmpty || value.contains(RegExp(r'\s'))) return false;
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.contains('.');
  }

  ShopFormError? _nameError() =>
      _name.trim().isEmpty ? ShopFormError.nameEmpty : null;

  /// The link is optional, but must be a link when filled in.
  ShopFormError? _mapsUrlError() =>
      _mapsUrl.trim().isNotEmpty && !isValidLink(_mapsUrl)
      ? ShopFormError.mapsUrlInvalid
      : null;

  void _onCars(List<Car> cars) {
    _carsLoaded = true;
    final ids = {for (final car in cars) car.id};
    // Stop listening to cars that were deleted.
    for (final id in _categorySubs.keys.toList()) {
      if (!ids.contains(id)) {
        _categorySubs.remove(id)?.cancel();
        _customByCar.remove(id);
      }
    }
    // Start listening to new cars.
    for (final id in ids) {
      if (_categorySubs.containsKey(id)) continue;
      _customByCar[id] = null;
      _categorySubs[id] = _categories
          .watchCategories(id)
          .listen(
            (list) => _set(() => _customByCar[id] = list),
            onError: _onError,
          );
    }
    notifyListeners();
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
    _carsSubscription?.cancel();
    for (final subscription in _categorySubs.values) {
      subscription.cancel();
    }
    super.dispose();
  }
}
