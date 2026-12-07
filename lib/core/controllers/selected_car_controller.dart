import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/car_repository.dart';
import '../data/user_repository.dart';
import '../models/app_user.dart';
import '../models/car.dart';
import '../services/auth_service.dart';

/// Builds the signed-in user's repositories once the uid is known.
typedef CarRepositoryFor = CarRepository Function(String uid);
typedef UserRepositoryFor = UserRepository Function(String uid);

/// App-wide: the signed-in user's cars and the one every screen shows.
/// Provided above MaterialApp in main.dart.
///
/// It listens by itself to the sign-in state, the user's cars and the
/// user document:
/// - After login it restores `AppUser.selectedCarId`.
/// - Without a saved choice, or when that car is deleted, it falls back to
///   the first car (oldest), and saves the new choice.
/// - With no cars, [selectedCar] is null.
/// - On logout everything clears.
class SelectedCarController extends ChangeNotifier {
  SelectedCarController(
    AuthService authService,
    this._carRepositoryFor,
    this._userRepositoryFor,
  ) {
    _authSubscription = authService.authStateChanges().listen(_onUid);
  }

  final CarRepositoryFor _carRepositoryFor;
  final UserRepositoryFor _userRepositoryFor;
  late final StreamSubscription<String?> _authSubscription;
  StreamSubscription<List<Car>>? _carsSubscription;
  StreamSubscription<AppUser?>? _userSubscription;
  UserRepository? _users;

  String? _uid;
  List<Car> _cars = const [];
  String? _selectedId;
  String? _savedId;
  String? _pendingId;
  bool _carsLoaded = false;
  bool _userLoaded = false;
  Object? _error;

  /// The signed-in user's uid, or null when signed out.
  String? get uid => _uid;

  /// Oldest first.
  List<Car> get cars => _cars;

  /// The car every screen shows. Null when signed out or with no cars.
  Car? get selectedCar {
    for (final car in _cars) {
      if (car.id == _selectedId) return car;
    }
    return null;
  }

  /// Signed in, but the cars have not arrived yet.
  bool get isLoading => _uid != null && !_carsLoaded && _error == null;

  /// Why the cars could not be read, if they could not.
  Object? get error => _error;

  /// Shows [carId] on every screen and saves the choice. A car that was
  /// just added and has not arrived in [cars] yet is selected as soon as it
  /// does.
  void select(String carId) {
    if (_cars.any((car) => car.id == carId)) {
      _selectedId = carId;
      _pendingId = null;
    } else {
      _pendingId = carId;
    }
    _save(carId);
    notifyListeners();
  }

  void _onUid(String? uid) {
    if (uid == _uid) return;
    _carsSubscription?.cancel();
    _userSubscription?.cancel();
    _uid = uid;
    _cars = const [];
    _selectedId = null;
    _savedId = null;
    _pendingId = null;
    _carsLoaded = false;
    _userLoaded = false;
    _error = null;
    _users = null;
    if (uid != null) {
      final users = _users = _userRepositoryFor(uid);
      _carsSubscription = _carRepositoryFor(uid).watchCars().listen(
        _onCars,
        onError: (Object error) {
          _error = error;
          notifyListeners();
        },
      );
      _userSubscription = users.watchUser().listen(
        _onUser,
        onError: (Object _) {
          // Without the user document, fall back to the first car.
          _userLoaded = true;
          _resolve();
        },
      );
    }
    notifyListeners();
  }

  void _onCars(List<Car> cars) {
    _cars = cars;
    _carsLoaded = true;
    _error = null;
    _resolve();
  }

  void _onUser(AppUser? user) {
    _savedId = user?.selectedCarId;
    _userLoaded = true;
    _resolve();
  }

  void _resolve() {
    bool exists(String? id) => id != null && _cars.any((car) => car.id == id);
    if (exists(_pendingId)) {
      _savedId = _pendingId;
      _pendingId = null;
    }
    final next = exists(_savedId)
        ? _savedId
        : exists(_selectedId)
        ? _selectedId
        : (_cars.isEmpty ? null : _cars.first.id);
    _selectedId = next;
    // Save only once both have loaded, so a slow user document does not
    // overwrite the saved choice with the first car.
    if (_carsLoaded && _userLoaded && _pendingId == null && next != _savedId) {
      _save(next);
    }
    notifyListeners();
  }

  void _save(String? carId) {
    _savedId = carId;
    _users?.setSelectedCar(carId);
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _carsSubscription?.cancel();
    _userSubscription?.cancel();
    super.dispose();
  }
}
