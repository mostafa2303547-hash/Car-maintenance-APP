import 'package:flutter/foundation.dart';

import '../../../core/data/car_repository.dart';

/// My cars: deleting a car. The list itself comes from the app-wide
/// SelectedCarController; the view asks for confirmation first.
class CarListController extends ChangeNotifier {
  CarListController(this._cars);

  final CarRepository _cars;

  String? _deletingId;
  bool _failed = false;

  /// The car being deleted, while it is.
  String? get deletingId => _deletingId;

  /// The last delete failed.
  bool get failed => _failed;

  /// Deletes the car with its parts, readings, repairs and custom
  /// categories. Returns true when done. Does nothing while another delete
  /// runs.
  Future<bool> delete(String carId) async {
    if (_deletingId != null) return false;
    _deletingId = carId;
    _failed = false;
    notifyListeners();
    try {
      await _cars.deleteCar(carId);
      return true;
    } catch (_) {
      _failed = true;
      return false;
    } finally {
      _deletingId = null;
      notifyListeners();
    }
  }
}
