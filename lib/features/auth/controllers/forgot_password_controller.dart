import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/services/auth_failure.dart';
import '../../../core/services/auth_service.dart';
import '../validators.dart';
import 'auth_form_status.dart';

/// A stream that fires once a second; tests pass their own.
typedef SecondTicker = Stream<void> Function();

Stream<void> _everySecond() =>
    Stream<void>.periodic(const Duration(seconds: 1));

/// The Forgot password screen. Success means "if this email has an
/// account, a reset link is on its way": the screen never says whether the
/// account exists. After each link the user waits [resendWait] before they
/// can ask for another one.
class ForgotPasswordController extends ChangeNotifier {
  ForgotPasswordController(
    this._authService, {
    this._ticker = _everySecond,
    this.resendWait = const Duration(seconds: 60),
  });

  final AuthService _authService;
  final SecondTicker _ticker;
  final Duration resendWait;

  AuthFormStatus _status = AuthFormStatus.idle;
  AuthFailureCode? _error;
  String? _emailError;
  bool _linkSent = false;
  int _secondsLeft = 0;
  StreamSubscription<void>? _countdown;

  AuthFormStatus get status => _status;
  bool get isLoading => _status == AuthFormStatus.loading;

  /// Why sending failed. Null unless [status] is error.
  AuthFailureCode? get error => _error;

  /// ARB key of the email message, null when the email is valid.
  String? get emailError => _emailError;

  /// A link was sent at least once: show the spam hint and Resend.
  bool get linkSent => _linkSent;

  /// Seconds until Resend is allowed; 0 when it is.
  int get resendSecondsLeft => _secondsLeft;

  /// A new link can be asked for now.
  bool get canSend => !isLoading && _secondsLeft == 0;

  /// Checks the email when the user leaves its field.
  void checkEmail(String email) {
    final next = errorOnLeave(email, _emailError, validateEmail(email));
    if (next == _emailError) return;
    _emailError = next;
    notifyListeners();
  }

  /// Sends the link (also used by Resend). Returns true when it was sent.
  /// Does nothing while a request runs or the resend wait is not over.
  Future<bool> submit(String email) async {
    if (!canSend) return false;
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
      _linkSent = true;
      _startCountdown();
      return true;
    } on AuthFailure catch (failure) {
      _status = AuthFormStatus.error;
      _error = failure.code;
      return false;
    } finally {
      if (!_disposed) notifyListeners();
    }
  }

  void _startCountdown() {
    _countdown?.cancel();
    _secondsLeft = resendWait.inSeconds;
    _countdown = _ticker().listen((_) {
      _secondsLeft--;
      if (_secondsLeft <= 0) {
        _secondsLeft = 0;
        _countdown?.cancel();
        _countdown = null;
      }
      notifyListeners();
    });
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _countdown?.cancel();
    super.dispose();
  }
}
