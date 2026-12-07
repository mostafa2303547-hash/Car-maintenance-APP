import 'package:flutter/foundation.dart';

import '../../../core/data/user_repository.dart';
import '../../../core/models/app_user.dart';
import '../../../core/services/auth_failure.dart';
import '../../../core/services/auth_service.dart';
import '../validators.dart';
import 'auth_form_status.dart';

/// Builds the user's repository once the uid exists (only after sign up).
typedef UserRepositoryFactory = UserRepository Function(String uid);

/// The Sign up screen: creates the login, then saves users/{uid}.
class SignUpController extends ChangeNotifier {
  SignUpController(this._authService, this._userRepositoryFor);

  final AuthService _authService;
  final UserRepositoryFactory _userRepositoryFor;

  AuthFormStatus _status = AuthFormStatus.idle;
  AuthFailureCode? _error;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  AuthFormStatus get status => _status;
  bool get isLoading => _status == AuthFormStatus.loading;

  /// Why the last sign up failed. Null unless [status] is error.
  AuthFailureCode? get error => _error;

  /// ARB keys of the field messages, null when the field is valid.
  String? get nameError => _nameError;
  String? get emailError => _emailError;
  String? get passwordError => _passwordError;
  String? get confirmError => _confirmError;

  /// [languageCode] is the app's current language, saved on the profile.
  /// Returns true when the account was created. Does nothing while a sign
  /// up is running.
  Future<bool> submit({
    required String name,
    required String email,
    required String password,
    required String confirm,
    required String languageCode,
  }) async {
    if (isLoading) return false;
    _nameError = validateName(name);
    _emailError = validateEmail(email);
    _passwordError = validatePassword(password);
    _confirmError = validateConfirmPassword(password, confirm);
    _error = null;
    if (_nameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _confirmError != null) {
      _status = AuthFormStatus.idle;
      notifyListeners();
      return false;
    }

    _status = AuthFormStatus.loading;
    notifyListeners();
    final trimmedEmail = email.trim();
    try {
      final uid = await _authService.signUp(
        email: trimmedEmail,
        password: password,
      );
      _userRepositoryFor(uid).saveUser(
        AppUser(
          id: uid,
          name: name.trim(),
          email: trimmedEmail,
          language: languageCode,
        ),
      );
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
