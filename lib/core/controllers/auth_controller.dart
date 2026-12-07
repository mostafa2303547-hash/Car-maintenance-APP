import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

/// App-wide sign-in state. Provided above MaterialApp; the splash screen
/// waits for [isReady], then goes to Login or Home.
class AuthController extends ChangeNotifier {
  AuthController(this._authService) {
    _subscription = _authService.authStateChanges().listen(_onAuthChanged);
  }

  final AuthService _authService;
  late final StreamSubscription<String?> _subscription;

  String? _uid;
  bool _isReady = false;

  /// The signed-in user's uid, or null when signed out.
  String? get uid => _uid;
  bool get isSignedIn => _uid != null;

  /// True once the first sign-in state has arrived. Before that, the app
  /// does not know yet whether someone is signed in.
  bool get isReady => _isReady;

  Future<void> signOut() => _authService.signOut();

  void _onAuthChanged(String? uid) {
    if (_isReady && uid == _uid) return;
    _uid = uid;
    _isReady = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
