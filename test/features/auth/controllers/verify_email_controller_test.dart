import 'package:car_maintenance/core/services/auth_failure.dart';
import 'package:car_maintenance/features/auth/controllers/verify_email_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_auth_service.dart';

void main() {
  late FakeAuthService auth;
  // A clock the tests move by hand, together with the fake timers.
  late DateTime now;
  DateTime clock() => now;

  setUp(() async {
    now = DateTime(2026, 12, 10, 9);
    auth = FakeAuthService(clock: clock);
    await auth.signUp(email: 'new@b.com', password: 'blue tiger river');
  });

  tearDown(() => auth.close());

  /// Moves the clock and the timers on by [duration].
  Future<void> wait(WidgetTester tester, Duration duration) async {
    now = now.add(duration);
    await tester.pump(duration);
  }

  VerifyEmailController create() {
    final controller = VerifyEmailController(auth, clock: clock);
    addTearDown(controller.dispose);
    return controller;
  }

  testWidgets('resend waits 60 seconds, then sends and waits again', (
    tester,
  ) async {
    final controller = create();
    expect(controller.email, 'new@b.com');
    expect(controller.secondsLeft, 60);
    expect(controller.canResend, isFalse);

    await controller.resend();
    expect(auth.verificationEmails, ['new@b.com']);

    await wait(tester, const Duration(seconds: 59));
    expect(controller.secondsLeft, 1);
    await wait(tester, const Duration(seconds: 1));
    expect(controller.secondsLeft, 0);
    expect(controller.canResend, isTrue);

    await controller.resend();
    expect(auth.verificationEmails, ['new@b.com', 'new@b.com']);
    expect(controller.message, VerifyEmailMessage.sent);
    expect(controller.secondsLeft, 60);
  });

  testWidgets('counts down one second at a time and tells the screen', (
    tester,
  ) async {
    final controller = create();
    final seen = <int>[];
    controller.addListener(() => seen.add(controller.secondsLeft));

    for (var i = 0; i < 5; i++) {
      await wait(tester, const Duration(seconds: 1));
    }
    expect(seen, [59, 58, 57, 56, 55]);
  });

  testWidgets('time spent in the background counts (no frozen timer)', (
    tester,
  ) async {
    final controller = create();
    // The user leaves to open the email: the timer does not fire, but the
    // clock moves on 45 seconds.
    now = now.add(const Duration(seconds: 45));
    expect(controller.secondsLeft, 15);
    // Back in the app, the next tick shows the right time.
    await wait(tester, const Duration(seconds: 1));
    expect(controller.secondsLeft, 14);
    now = now.add(const Duration(minutes: 3));
    expect(controller.secondsLeft, 0);
    expect(controller.canResend, isTrue);
  });

  testWidgets('never goes negative or above the full wait', (tester) async {
    final controller = create();
    now = now.add(const Duration(hours: 1));
    expect(controller.secondsLeft, 0);
    // The phone's clock moved back a day.
    now = DateTime(2026, 12, 9, 9);
    expect(controller.secondsLeft, 60);
  });

  testWidgets('reopening the screen keeps the remaining wait', (tester) async {
    final first = create();
    await wait(tester, const Duration(seconds: 20));
    expect(first.secondsLeft, 40);

    final second = create();
    expect(second.secondsLeft, 40);
  });

  testWidgets('with no email sent in this app run, resend works at once', (
    tester,
  ) async {
    auth.verificationEmailSentAt = null;
    final controller = create();
    expect(controller.secondsLeft, 0);
    expect(controller.canResend, isTrue);
    await controller.resend();
    expect(auth.verificationEmails, ['new@b.com', 'new@b.com']);
    expect(controller.secondsLeft, 60);
  });

  testWidgets('taps while waiting send nothing', (tester) async {
    final controller = create();
    await controller.resend();
    await controller.resend();
    expect(auth.verificationEmails, ['new@b.com']);
    expect(auth.calls.where((c) => c == 'sendEmailVerification'), isEmpty);
  });

  testWidgets('too many requests starts the wait again', (tester) async {
    auth.verificationEmailSentAt = null;
    final controller = create();
    auth.nextError = AuthFailureCode.tooManyRequests;
    await controller.resend();
    expect(controller.message, VerifyEmailMessage.failed);
    expect(controller.error, AuthFailureCode.tooManyRequests);
    expect(controller.secondsLeft, 60);
    expect(controller.canResend, isFalse);
  });

  testWidgets('a network failure lets the user try again at once', (
    tester,
  ) async {
    auth.verificationEmailSentAt = null;
    final controller = create();
    auth.nextError = AuthFailureCode.network;
    await controller.resend();
    expect(controller.message, VerifyEmailMessage.failed);
    expect(controller.canResend, isTrue);
  });

  testWidgets('disposing stops the timer (no update after dispose)', (
    tester,
  ) async {
    final controller = VerifyEmailController(auth, clock: clock);
    var updates = 0;
    controller.addListener(() => updates++);
    controller.dispose();
    await wait(tester, const Duration(seconds: 5));
    expect(updates, 0);
  });

  testWidgets('I have verified checks with Firebase', (tester) async {
    final controller = create();

    expect(await controller.checkVerified(), isFalse);
    expect(controller.message, VerifyEmailMessage.notVerifiedYet);

    auth.verify('new@b.com');
    expect(await controller.checkVerified(), isTrue);
    expect(controller.message, isNull);
  });

  testWidgets('a failed check shows why', (tester) async {
    final controller = create();
    auth.nextError = AuthFailureCode.network;
    expect(await controller.checkVerified(), isFalse);
    expect(controller.message, VerifyEmailMessage.failed);
    expect(controller.error, AuthFailureCode.network);
  });

  testWidgets('log out signs out', (tester) async {
    final controller = create();
    expect(await controller.logout(), isTrue);
    expect(auth.currentEmail, isNull);
  });
}
