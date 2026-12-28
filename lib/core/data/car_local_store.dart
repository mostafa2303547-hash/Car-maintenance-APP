import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/car.dart';

/// Create, read, update and delete the cars saved on the phone with
/// shared_preferences: one JSON list per user. The screens read cars from
/// here (through `CarRepository`), so they work without internet.
///
/// The app makes one store (main.dart), because [changes] only tells about
/// writes made through the same one.
class CarLocalStore {
  CarLocalStore(this._prefs);

  final SharedPreferences _prefs;
  final _changes = StreamController<String>.broadcast();

  static String keyFor(String uid) => 'cars_$uid';

  /// Fires after each change to [uid]'s cars.
  Stream<void> changes(String uid) => _changes.stream.where((id) => id == uid);

  /// Whether a list was ever saved for [uid], also an empty one.
  bool hasList(String uid) => _prefs.containsKey(keyFor(uid));

  /// Create. Returns false when a car with this id is already saved.
  bool create(String uid, Car car) {
    if (read(uid, car.id) != null) return false;
    return replaceAll(uid, [...readAll(uid), car]);
  }

  /// Read all, oldest first. Empty when nothing is saved, or when the saved
  /// text is damaged: the server's copy then replaces it.
  List<Car> readAll(String uid) {
    final text = _prefs.getString(keyFor(uid));
    if (text == null) return [];
    try {
      return [for (final json in jsonDecode(text) as List) _fromJson(json)];
    } catch (error) {
      log('Damaged car list', name: 'CarLocalStore', error: error);
      return [];
    }
  }

  /// Read one. Null when it is not saved.
  Car? read(String uid, String carId) {
    for (final car in readAll(uid)) {
      if (car.id == carId) return car;
    }
    return null;
  }

  /// Update. Returns false when the car is not saved.
  bool update(String uid, Car car) {
    if (read(uid, car.id) == null) return false;
    replaceAll(uid, [
      for (final saved in readAll(uid)) saved.id == car.id ? car : saved,
    ]);
    return true;
  }

  /// Delete. Returns false when the car is not saved.
  bool delete(String uid, String carId) {
    if (read(uid, carId) == null) return false;
    return replaceAll(uid, [
      for (final saved in readAll(uid))
        if (saved.id != carId) saved,
    ]);
  }

  /// Saves [cars] as the whole list. Returns false when nothing changed.
  bool replaceAll(String uid, List<Car> cars) {
    final text = _toText(cars);
    if (text == _toText(readAll(uid))) return false;
    // Readable at once; the phone's storage follows in the background.
    unawaited(_prefs.setString(keyFor(uid), text));
    _changes.add(uid);
    return true;
  }

  /// Removes [uid]'s list (the account was deleted).
  void clear(String uid) {
    unawaited(_prefs.remove(keyFor(uid)));
    _changes.add(uid);
  }

  static String _toText(List<Car> cars) {
    final sorted = [...cars]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return jsonEncode([for (final car in sorted) _toJson(car)]);
  }

  /// JSON has no dates: they are saved as microseconds since 1970.
  static Map<String, dynamic> _toJson(Car car) => {
    ...car.toMap(),
    'id': car.id,
    'lastReadingDate': car.lastReadingDate.microsecondsSinceEpoch,
    'createdAt': car.createdAt.microsecondsSinceEpoch,
  };

  static Car _fromJson(dynamic json) => Car.fromMap(json['id'] as String, {
    ...json as Map<String, dynamic>,
    'lastReadingDate': DateTime.fromMicrosecondsSinceEpoch(
      json['lastReadingDate'] as int,
    ),
    'createdAt': DateTime.fromMicrosecondsSinceEpoch(json['createdAt'] as int),
  });
}
