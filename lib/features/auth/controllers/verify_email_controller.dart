import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/services/auth_failure.dart';
import '../../../core/services/auth_service.dart';

/// What the last action on the Verify email screen found.
enum VerifyEmailMessage { notVerifiedYet, sent, failed }

/// The Verify email screen: shown after sign up, and on every start while
/// the account's email is not verified. The user opens the link in the
/// email, then taps "I've verified"; they can resend the email once a
/// minute, or log out.
class VerifyEmailController extends ChangeNotifier {
  VerifyEmailController(
    this._authService, {
    this.cooldown = const Duration(seconds: 60),
  }) {
    // The sign-up email was just sent, so resending waits a minute.
    _startCooldown();
  }

  final AuthService _authService;
  final Duration cooldown;

  Timer? _timer;
  int _secondsLeft = 0;
  bool _busy = false;
  VerifyEmailMessage? _message;
  AuthFailureCode? _error;
  bool _disposed = false;

  String get email => _authService.currentEmail ?? '';

  /// Seconds until "Resend email" works again; 0 when it does.
  int get secondsLeft => _secondsLeft;
  bool get canResend => _secondsLeft == 0 && !_busy;
  bool get isBusy => _busy;

  /// The note under the buttons; null for none.
  VerifyEmailMessage? get message => _message;

  /// Why the last action failed, when [message] is failed.
  AuthFailureCode? get error => _error;

  /// Returns true when the email is now verified, so the view can go on.
  Future<bool> checkVerified() async {
    if (_busy) return false;
    _setBusy(true);
    try {
      final verified = await _authService.reloadEmailVerified();
      _message = verified ? null : VerifyEmailMessage.notVerifiedYet;
      return verified;
    } on AuthFailure catch (failure) {
      _fail(failure.code);
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> resend() async {
    if (!canResend) return;
    _setBusy(true);
    try {
      await _authService.sendEmailVerification();
      _message = VerifyEmailMessage.sent;
      _startCooldown();
    } on AuthFailure catch (failure) {
      _fail(failure.code);
    } finally {
      _setBusy(false);
    }
  }

  /// Returns false if signing out failed.
  Future<bool> logout() async {
    try {
      await _authService.signOut();
      return true;
    } catch (_) {
      return false;
    }
  }

  void _fail(AuthFailureCode code) {
    _message = VerifyEmailMessage.failed;
    _error = code;
  }

  void _startCooldown() {
    _timer?.cancel();
    _secondsLeft = cooldown.inSeconds;
    if (_secondsLeft == 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _secondsLeft--;
      if (_secondsLeft <= 0) {
        _secondsLeft = 0;
        timer.cancel();
      }
      if (!_disposed) notifyListeners();
    });
  }

  void _setBusy(bool busy) {
    _busy = busy;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
