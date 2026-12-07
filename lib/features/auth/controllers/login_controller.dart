import 'package:flutter/foundation.dart';

import '../../../core/services/auth_failure.dart';
import '../../../core/services/auth_service.dart';
import '../validators.dart';
import 'auth_form_status.dart';

/// The Login screen. After a successful sign in, `AuthController` sees the
/// new user and the app moves on to Home.
class LoginController extends ChangeNotifier {
  LoginController(this._authService);

  final AuthService _authService;

  AuthFormStatus _status = AuthFormStatus.idle;
  AuthFailureCode? _error;
  String? _emailError;
  String? _passwordError;

  AuthFormStatus get status => _status;
  bool get isLoading => _status == AuthFormStatus.loading;

  /// Why the last sign in failed. Null unless [status] is error.
  AuthFailureCode? get error => _error;

  /// ARB keys of the field messages, null when the field is valid.
  String? get emailError => _emailError;
  String? get passwordError => _passwordError;

  /// Checks the email when the user leaves its field.
  void checkEmail(String email) {
    _update(
      () =>
          _emailError = errorOnLeave(email, _emailError, validateEmail(email)),
    );
  }

  /// Checks the password when the user leaves its field. Login only needs
  /// it to be filled in: old accounts may have shorter passwords.
  void checkPassword(String password) {
    _update(
      () => _passwordError = errorOnLeave(
        password,
        _passwordError,
        password.isEmpty ? errorFieldRequired : null,
      ),
    );
  }

  void _update(void Function() change) {
    final before = (_emailError, _passwordError);
    change();
    if (before != (_emailError, _passwordError)) notifyListeners();
  }

  /// Returns true when signed in. Does nothing while a sign in is running.
  Future<bool> submit({required String email, required String password}) async {
    if (isLoading) return false;
    _emailError = validateEmail(email);
    _passwordError = password.isEmpty ? errorFieldRequired : null;
    _error = null;
    if (_emailError != null || _passwordError != null) {
      _status = AuthFormStatus.idle;
      notifyListeners();
      return false;
    }

    _status = AuthFormStatus.loading;
    notifyListeners();
    try {
      await _authService.signIn(email: email.trim(), password: password);
      _status = AuthFormStatus.success;
      return true;
    } on AuthFailure catch (failure) {
      _status = AuthFormStatus.error;
      _error = failure.code;
      return false;
    } finally {
      notifyListeners();
    }
  }
}
