import 'package:flutter/foundation.dart';

import '../../../core/data/car_repository.dart';
import '../../../core/services/auth_service.dart';

/// Builds the user's car repository once the uid is known.
typedef CarRepositoryFactory = CarRepository Function(String uid);

/// Where the splash screen goes next.
enum SplashRoute { login, verifyEmail, addFirstCar, home }

/// Shows the splash for at least [minDelay], then picks the first screen:
/// Login when signed out, Verify email while the account's email is not
/// verified, "Add your first car" when signed in with no car, otherwise
/// Home.
class SplashController extends ChangeNotifier {
  SplashController(
    this._authService,
    this._carRepositoryFor, {
    this.minDelay = const Duration(milliseconds: 1500),
  });

  final AuthService _authService;
  final CarRepositoryFactory _carRepositoryFor;
  final Duration minDelay;

  SplashRoute? _route;
  bool _started = false;
  bool _disposed = false;

  /// Null until the next screen is known.
  SplashRoute? get route => _route;

  /// Runs once; later calls do nothing.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    final results = await Future.wait([
      Future<void>.delayed(minDelay),
      _decide(),
    ]);
    if (_disposed) return;
    _route = results[1] as SplashRoute;
    notifyListeners();
  }

  Future<SplashRoute> _decide() async {
    final String? uid;
    try {
      uid = await _authService.authStateChanges().first;
    } catch (_) {
      // No sign-in state could be read: ask the user to log in.
      return SplashRoute.login;
    }
    if (uid == null) return SplashRoute.login;
    if (!_authService.isEmailVerified) return SplashRoute.verifyEmail;
    try {
      // Comes from the phone's copy first, so this works offline.
      final cars = await _carRepositoryFor(uid).watchCars().first;
      return cars.isEmpty ? SplashRoute.addFirstCar : SplashRoute.home;
    } catch (_) {
      // Signed in but the cars could not be read: Home shows its own
      // empty or error state.
      return SplashRoute.home;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
