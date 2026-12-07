import 'package:flutter/foundation.dart';

import '../../../core/services/auth_failure.dart';
import '../../../core/services/auth_service.dart';
import '../validators.dart';
import 'auth_form_status.dart';

/// The Forgot password screen. Success means "if this email has an
/// account, a reset link is on its way": the screen never says whether the
/// account exists.
class ForgotPasswordController extends ChangeNotifier {
  ForgotPasswordController(this._authService);

  final AuthService _authService;

  AuthFormStatus _status = AuthFormStatus.idle;
  AuthFailureCode? _error;
  String? _emailError;

  AuthFormStatus get status => _status;
  bool get isLoading => _status == AuthFormStatus.loading;

  /// Why sending failed. Null unless [status] is error.
  AuthFailureCode? get error => _error;

  /// ARB key of the email message, null when the email is valid.
  String? get emailError => _emailError;

  /// Returns true when the reset email was requested. Does nothing while a
  /// request is running.
  Future<bool> submit(String email) async {
    if (isLoading) return false;
    _emailError = validateEmail(email);
    _error = null;
    if (_emailError != null) {
      _status = AuthFormStatus.idle;
      notifyListeners();
      return false;
    }

    _status = AuthFormStatus.loading;
    notifyListeners();
    try {
      await _authService.sendPasswordReset(email.trim());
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
