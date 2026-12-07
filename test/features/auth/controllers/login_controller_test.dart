import 'dart:async';

import 'package:car_maintenance/core/services/auth_failure.dart';
import 'package:car_maintenance/features/auth/controllers/auth_form_status.dart';
import 'package:car_maintenance/features/auth/controllers/login_controller.dart';
import 'package:car_maintenance/features/auth/validators.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_auth_service.dart';

void main() {
  late FakeAuthService auth;
  late LoginController controller;

  setUp(() {
    auth = FakeAuthService(users: {'a@b.com': 'secret1'});
    controller = LoginController(auth);
  });

  tearDown(() => auth.close());

  test('invalid input never calls the service', () async {
    expect(
      await controller.submit(email: 'not-an-email', password: ''),
      isFalse,
    );
    expect(auth.calls, isEmpty);
    expect(controller.emailError, errorEmailInvalid);
    expect(controller.passwordError, errorFieldRequired);
    expect(controller.status, AuthFormStatus.idle);
    expect(controller.error, isNull);
  });

  test('wrong credentials', () async {
    expect(
      await controller.submit(email: 'a@b.com', password: 'wrong12'),
      isFalse,
    );
    expect(controller.status, AuthFormStatus.error);
    expect(controller.error, AuthFailureCode.wrongCredentials);
  });

  test('network error', () async {
    auth.nextError = AuthFailureCode.network;
    expect(
      await controller.submit(email: 'a@b.com', password: 'secret1'),
      isFalse,
    );
    expect(controller.status, AuthFormStatus.error);
    expect(controller.error, AuthFailureCode.network);
  });

  test('success trims the email and clears the error', () async {
    auth.nextError = AuthFailureCode.network;
    await controller.submit(email: 'a@b.com', password: 'secret1');

    expect(
      await controller.submit(email: '  a@b.com ', password: 'secret1'),
      isTrue,
    );
    expect(controller.status, AuthFormStatus.success);
    expect(controller.error, isNull);
    expect(auth.currentEmail, 'a@b.com');
  });

  test('ignores a second submit while loading', () async {
    auth.gate = Completer<void>();
    final first = controller.submit(email: 'a@b.com', password: 'secret1');
    expect(controller.isLoading, isTrue);

    expect(
      await controller.submit(email: 'a@b.com', password: 'secret1'),
      isFalse,
    );
    auth.gate!.complete();
    expect(await first, isTrue);
    expect(auth.calls, ['signIn']);
  });

  test(
    'leaving a field checks it, but an untouched empty field stays quiet',
    () {
      var notified = 0;
      controller.addListener(() => notified++);
      controller.checkEmail('');
      controller.checkPassword('');
      expect(controller.emailError, isNull);
      expect(controller.passwordError, isNull);
      expect(notified, 0);

      controller.checkEmail('a@');
      expect(controller.emailError, errorEmailInvalid);
      controller.checkEmail('a@b.com');
      expect(controller.emailError, isNull);
      // Login accepts any non-empty password (old accounts may be shorter).
      controller.checkPassword('123');
      expect(controller.passwordError, isNull);
      expect(notified, 2);
    },
  );
}
