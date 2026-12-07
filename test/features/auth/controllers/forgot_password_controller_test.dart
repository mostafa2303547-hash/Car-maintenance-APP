import 'package:car_maintenance/core/services/auth_failure.dart';
import 'package:car_maintenance/features/auth/controllers/auth_form_status.dart';
import 'package:car_maintenance/features/auth/controllers/forgot_password_controller.dart';
import 'package:car_maintenance/features/auth/validators.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_auth_service.dart';

void main() {
  late FakeAuthService auth;
  late ForgotPasswordController controller;

  setUp(() {
    auth = FakeAuthService(users: {'a@b.com': 'secret1'});
    controller = ForgotPasswordController(auth);
  });

  tearDown(() => auth.close());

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
}
