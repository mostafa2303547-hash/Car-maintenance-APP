import 'dart:async';

import 'package:car_maintenance/core/services/auth_failure.dart';
import 'package:car_maintenance/core/services/auth_service.dart';

/// In-memory [AuthService] for controller tests. Set [nextError] to make the
/// next call fail; [calls] records every method called, in order.
class FakeAuthService implements AuthService {
  FakeAuthService({Map<String, String>? users}) : users = users ?? {};

  /// email -> password.
  final Map<String, String> users;

  /// The next call throws `AuthFailure(nextError)`, then it is cleared.
  AuthFailureCode? nextError;

  /// Set to keep sign in and sign up waiting, to test double submits.
  Completer<void>? gate;

  final List<String> calls = [];
  final List<String> resetEmails = [];

  final _authState = StreamController<String?>.broadcast();
  String? _currentEmail;

  static String uidFor(String email) => 'uid-$email';

  /// Pushes a sign-in state as Firebase would.
  void emitAuthState(String? uid) => _authState.add(uid);

  Future<void> close() => _authState.close();

  @override
  Stream<String?> authStateChanges() => _authState.stream;

  @override
  String? get currentUid =>
      _currentEmail == null ? null : uidFor(_currentEmail!);

  @override
  String? get currentEmail => _currentEmail;

  @override
  Future<String> signUp({
    required String email,
    required String password,
  }) async {
    calls.add('signUp');
    await _wait();
    _throwIfError();
    if (users.containsKey(email)) {
      throw const AuthFailure(AuthFailureCode.emailAlreadyInUse);
    }
    users[email] = password;
    _signInAs(email);
    return uidFor(email);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    calls.add('signIn');
    await _wait();
    _throwIfError();
    if (users[email] != password) {
      throw const AuthFailure(AuthFailureCode.wrongCredentials);
    }
    _signInAs(email);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    calls.add('sendPasswordReset');
    _throwIfError();
    // Like the real service: an unknown email still succeeds.
    if (users.containsKey(email)) resetEmails.add(email);
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    _throwIfError();
    _currentEmail = null;
    _authState.add(null);
  }

  @override
  Future<void> reauthenticate(String password) async {
    calls.add('reauthenticate');
    _throwIfError();
    if (_currentEmail == null || users[_currentEmail] != password) {
      throw const AuthFailure(AuthFailureCode.wrongCredentials);
    }
  }

  @override
  Future<void> deleteLogin() async {
    calls.add('deleteLogin');
    _throwIfError();
    users.remove(_currentEmail);
    _currentEmail = null;
    _authState.add(null);
  }

  void _signInAs(String email) {
    _currentEmail = email;
    _authState.add(uidFor(email));
  }

  Future<void> _wait() async {
    final gate = this.gate;
    if (gate != null) await gate.future;
  }

  void _throwIfError() {
    final error = nextError;
    if (error == null) return;
    nextError = null;
    throw AuthFailure(error);
  }
}
