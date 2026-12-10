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
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    // Resending waits [cooldown] after the last email this app run sent
    // (sign up or an earlier resend). Without one, it works at once.
    final sentAt = _authService.verificationEmailSentAt;
    if (sentAt != null) _readyAt = sentAt.add(cooldown);
    _scheduleTick();
  }

  final AuthService _authService;
  final Duration cooldown;
  final DateTime Function() _clock;

  /// When "Resend email" works again; null when it already does. The
  /// countdown is worked out from the clock on every tick, so it stays
  /// right after the app was in the background (for example while the
  /// user opened the email), when timers do not run.
  DateTime? _readyAt;
  Timer? _timer;
  bool _busy = false;
  VerifyEmailMessage? _message;
  AuthFailureCode? _error;
  bool _disposed = false;

  String get email => _authService.currentEmail ?? '';

  /// Seconds until "Resend email" works again; 0 when it does.
  int get secondsLeft {
    final readyAt = _readyAt;
    if (readyAt == null) return 0;
    final left = readyAt.difference(_clock()).inMilliseconds;
    if (left <= 0) return 0;
    // Rounded up, so it shows 1 until the wait is really over, and never
    // more than the full wait (if the phone's clock was moved back).
    return ((left + 999) ~/ 1000).clamp(0, cooldown.inSeconds);
  }

  bool get canResend => secondsLeft == 0 && !_busy;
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
      _error = null;
      _startCooldown();
    } on AuthFailure catch (failure) {
      _fail(failure.code);
      // Firebase refused because emails were sent too often: wait again
      // instead of letting the user hit the same error on every tap.
      if (failure.code == AuthFailureCode.tooManyRequests) _startCooldown();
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
    _readyAt = _clock().add(cooldown);
    _scheduleTick();
  }

  /// One timer at a time, firing when the shown number of seconds changes;
  /// none once the wait is over.
  void _scheduleTick() {
    _timer?.cancel();
    _timer = null;
    final readyAt = _readyAt;
    if (_disposed || readyAt == null) return;
    final left = readyAt.difference(_clock()).inMilliseconds;
    if (left <= 0) {
      _readyAt = null;
      return;
    }
    final untilNextSecond = left % 1000 == 0 ? 1000 : left % 1000;
    _timer = Timer(Duration(milliseconds: untilNextSecond), () {
      if (_disposed) return;
      _scheduleTick();
      notifyListeners();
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
