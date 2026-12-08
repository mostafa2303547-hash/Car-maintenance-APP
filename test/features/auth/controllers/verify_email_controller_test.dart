import 'package:car_maintenance/core/services/auth_failure.dart';
import 'package:car_maintenance/features/auth/controllers/verify_email_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_auth_service.dart';

void main() {
  late FakeAuthService auth;

  setUp(() async {
    auth = FakeAuthService();
    await auth.signUp(email: 'new@b.com', password: 'blue tiger river');
  });

  tearDown(() => auth.close());

  testWidgets('resend waits 60 seconds, then sends and waits again', (
    tester,
  ) async {
    final controller = VerifyEmailController(auth);
    addTearDown(controller.dispose);
    expect(controller.email, 'new@b.com');
    expect(controller.secondsLeft, 60);
    expect(controller.canResend, isFalse);

    await controller.resend();
    expect(auth.verificationEmails, ['new@b.com']);

    await tester.pump(const Duration(seconds: 59));
    expect(controller.secondsLeft, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(controller.canResend, isTrue);

    await controller.resend();
    expect(auth.verificationEmails, ['new@b.com', 'new@b.com']);
    expect(controller.message, VerifyEmailMessage.sent);
    expect(controller.secondsLeft, 60);
  });

  testWidgets('I have verified checks with Firebase', (tester) async {
    final controller = VerifyEmailController(auth);
    addTearDown(controller.dispose);

    expect(await controller.checkVerified(), isFalse);
    expect(controller.message, VerifyEmailMessage.notVerifiedYet);

    auth.verify('new@b.com');
    expect(await controller.checkVerified(), isTrue);
    expect(controller.message, isNull);
  });

  testWidgets('a failed check shows why', (tester) async {
    final controller = VerifyEmailController(auth);
    addTearDown(controller.dispose);
    auth.nextError = AuthFailureCode.network;
    expect(await controller.checkVerified(), isFalse);
    expect(controller.message, VerifyEmailMessage.failed);
    expect(controller.error, AuthFailureCode.network);
  });

  testWidgets('log out signs out', (tester) async {
    final controller = VerifyEmailController(auth);
    addTearDown(controller.dispose);
    expect(await controller.logout(), isTrue);
    expect(auth.currentEmail, isNull);
  });
}
