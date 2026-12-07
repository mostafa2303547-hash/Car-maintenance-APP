import 'dart:async';

import 'package:car_maintenance/core/services/auth_failure.dart';
import 'package:car_maintenance/features/auth/controllers/auth_form_status.dart';
import 'package:car_maintenance/features/auth/controllers/forgot_password_controller.dart';
import 'package:car_maintenance/features/auth/validators.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_auth_service.dart';

void main() {
  late FakeAuthService auth;
  late ForgotPasswordController controller;
  late StreamController<void> ticks;

  setUp(() {
    auth = FakeAuthService(users: {'a@b.com': 'secret1'});
    ticks = StreamController<void>.broadcast(sync: true);
    controller = ForgotPasswordController(auth, ticker: () => ticks.stream);
  });

  tearDown(() {
    controller.dispose();
    ticks.close();
    auth.close();
  });

  void tick(int times) {
    for (var i = 0; i < times; i++) {
      ticks.add(null);
    }
  }

  test('success for a known email', () async {
    expect(await controller.submit(' a@b.com '), isTrue);
    expect(controller.status, AuthFormStatus.success);
    expect(auth.resetEmails, ['a@b.com']);
  });

  test('success for an unknown email too', () async {
    expect(await controller.submit('nobody@b.com'), isTrue);
    expect(controller.status, AuthFormStatus.success);
    expect(controller.error, isNull);
    expect(auth.resetEmails, isEmpty);
  });

  test('an invalid email is rejected before calling the service', () async {
    expect(await controller.submit('nobody'), isFalse);
    expect(controller.emailError, errorEmailInvalid);
    expect(controller.status, AuthFormStatus.idle);
    expect(auth.calls, isEmpty);
  });

  test('a network error is reported', () async {
    auth.nextError = AuthFailureCode.network;
    expect(await controller.submit('a@b.com'), isFalse);
    expect(controller.status, AuthFormStatus.error);
    expect(controller.error, AuthFailureCode.network);
  });

  test('after a link, resend waits 60 seconds', () async {
    expect(controller.linkSent, isFalse);
    expect(await controller.submit('a@b.com'), isTrue);
    expect(controller.linkSent, isTrue);
    expect(controller.resendSecondsLeft, 60);
    expect(controller.canSend, isFalse);

    tick(18);
    expect(controller.resendSecondsLeft, 42);
    // Asking again during the wait does nothing.
    expect(await controller.submit('a@b.com'), isFalse);
    expect(auth.resetEmails, ['a@b.com']);

    tick(42);
    expect(controller.resendSecondsLeft, 0);
    expect(controller.canSend, isTrue);
    tick(5);
    expect(controller.resendSecondsLeft, 0);

    expect(await controller.submit('a@b.com'), isTrue);
    expect(auth.resetEmails, ['a@b.com', 'a@b.com']);
    expect(controller.resendSecondsLeft, 60);
  });

  test('a failed send starts no wait', () async {
    auth.nextError = AuthFailureCode.tooManyRequests;
    expect(await controller.submit('a@b.com'), isFalse);
    expect(controller.linkSent, isFalse);
    expect(controller.resendSecondsLeft, 0);
    expect(controller.canSend, isTrue);
  });

  test('leaving the email field checks it, but not when left empty', () {
    controller.checkEmail('');
    expect(controller.emailError, isNull);
    controller.checkEmail('nobody');
    expect(controller.emailError, errorEmailInvalid);
    controller.checkEmail('');
    expect(controller.emailError, errorFieldRequired);
    controller.checkEmail('a@b.com');
    expect(controller.emailError, isNull);
  });
}
