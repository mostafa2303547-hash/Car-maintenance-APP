import 'package:flutter/foundation.dart';

import '../../../core/data/car_repository.dart';
import '../../../core/models/car.dart';
import '../car_form_validator.dart';

/// The Add car and Edit car form.
///
/// Adding saves the car and its odometer as the first reading
/// (CarRepository.addCar). Editing changes only the name and weekly km
/// (CarRepository.updateCar): the odometer is read-only, because after the
/// first reading only a saved reading changes it.
class CarFormController extends ChangeNotifier {
  CarFormController(this._cars, {this.editing, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final CarRepository _cars;
  final DateTime Function() _now;

  /// The car being edited; null when adding.
  final Car? editing;

  bool get isEditing => editing != null;

  String? _nameError;
  String? _odometerError;
  String? _weeklyKmError;

  /// ARB keys of the field messages, null when the field is valid.
  String? get nameError => _nameError;
  String? get odometerError => _odometerError;
  String? get weeklyKmError => _weeklyKmError;

  /// Field checks when the user leaves a field. An empty field that shows
  /// no error yet stays quiet until Save.
  void checkName(String name) => _set(
    () => _nameError = _onLeave(name, _nameError, validateCarName(name)),
  );

  void checkOdometer(String odometer) => _set(
    () => _odometerError = _onLeave(
      odometer,
      _odometerError,
      validateOdometer(odometer),
    ),
  );

  void checkWeeklyKm(String weeklyKm) =>
      _set(() => _weeklyKmError = validateWeeklyKm(weeklyKm));

  /// Saves the car. Returns its id, or null when a field is invalid.
  String? save({
    required String name,
    required String odometer,
    required String weeklyKm,
  }) {
    _nameError = validateCarName(name);
    _odometerError = isEditing ? null : validateOdometer(odometer);
    _weeklyKmError = validateWeeklyKm(weeklyKm);
    notifyListeners();
    if (_nameError != null ||
        _odometerError != null ||
        _weeklyKmError != null) {
      return null;
    }

    final weekly = parseKm(weeklyKm);
    final car = editing;
    if (car != null) {
      _cars.updateCar(car.copyWith(name: name.trim(), weeklyKm: () => weekly));
      return car.id;
    }
    final now = _now();
    return _cars.addCar(
      Car(
        id: '',
        name: name.trim(),
        currentOdometer: parseKm(odometer)!,
        lastReadingDate: now,
        weeklyKm: weekly,
        createdAt: now,
      ),
    );
  }

  static String? _onLeave(String value, String? current, String? error) {
    if (value.trim().isEmpty && current == null) return null;
    return error;
  }

  void _set(void Function() change) {
    final before = (_nameError, _odometerError, _weeklyKmError);
    change();
    if (before != (_nameError, _odometerError, _weeklyKmError)) {
      notifyListeners();
    }
  }
}
