import 'package:flutter/foundation.dart';

import '../../../core/data/user_repository.dart';
import '../../../core/models/app_user.dart';
import '../../../core/services/auth_failure.dart';
import '../../../core/services/auth_service.dart';
import '../common_passwords.dart';
import '../password_strength.dart';
import '../validators.dart';
import 'auth_form_status.dart';

/// Builds the user's repository once the uid exists (only after sign up).
typedef UserRepositoryFactory = UserRepository Function(String uid);

/// The Sign up screen: creates the login, then saves users/{uid}.
class SignUpController extends ChangeNotifier {
  SignUpController(
    this._authService,
    this._userRepositoryFor, {
    this.commonPasswords = const AssetCommonPasswords(),
  });

  final AuthService _authService;
  final UserRepositoryFactory _userRepositoryFor;

  /// The list of common passwords sign up refuses.
  final CommonPasswords commonPasswords;
  Set<String> _common = const {};
  bool _commonLoaded = false;
  PasswordStrengthResult? _strength;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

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

  /// The strength meter's reading; null while the password is empty.
  PasswordStrengthResult? get strength => _strength;

  /// True once the password was checked (on leaving the field or on
  /// submit) and refused: the checklist then shows the missing kinds of
  /// character as errors.
  bool get flagMissingKinds => _passwordError != null;

  Future<void> _loadCommon() async {
    if (_commonLoaded) return;
    _common = await commonPasswords.load();
    _commonLoaded = true;
  }

  String? _validatePassword(String password, String email) =>
      validatePassword(password, email: email, commonPasswords: _common);

  /// Updates the strength meter on each change of the password. It never
  /// shows an error: errors wait until the user leaves the field.
  void passwordChanged(String password, {String email = ''}) {
    _strength = password.isEmpty
        ? null
        : scorePassword(password, email: email, commonPasswords: _common);
    notifyListeners();
    if (!_commonLoaded) {
      _loadCommon().then((_) {
        if (!_disposed && password.isNotEmpty) {
          _strength = scorePassword(
            password,
            email: email,
            commonPasswords: _common,
          );
          notifyListeners();
        }
      });
    }
  }

  /// Field checks when the user leaves a field.
  void checkName(String name) {
    _update(
      () => _nameError = errorOnLeave(name, _nameError, validateName(name)),
    );
  }

  void checkEmail(String email) {
    _update(
      () =>
          _emailError = errorOnLeave(email, _emailError, validateEmail(email)),
    );
  }

  /// Also rechecks Confirm password once it has been filled in, so a fixed
  /// mismatch clears.
  void checkPassword(String password, String confirm, {String email = ''}) {
    _update(() {
      _passwordError = errorOnLeave(
        password,
        _passwordError,
        _validatePassword(password, email),
      );
      if (confirm.isNotEmpty) {
        _confirmError = validateConfirmPassword(password, confirm);
      }
    });
  }

  void checkConfirm(String password, String confirm) {
    _update(
      () => _confirmError = errorOnLeave(
        confirm,
        _confirmError,
        validateConfirmPassword(password, confirm),
      ),
    );
  }

  void _update(void Function() change) {
    final before = (_nameError, _emailError, _passwordError, _confirmError);
    change();
    if (before != (_nameError, _emailError, _passwordError, _confirmError)) {
      notifyListeners();
    }
  }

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
    if (!_commonLoaded) {
      // Only the first time: the list is read once, under the spinner.
      _status = AuthFormStatus.loading;
      notifyListeners();
      await _loadCommon();
    }
    _nameError = validateName(name);
    _emailError = validateEmail(email);
    _passwordError = _validatePassword(password, email);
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
