import 'package:car_maintenance/core/controllers/auth_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_auth_service.dart';

void main() {
  late FakeAuthService auth;
  late AuthController controller;
  late int notifications;

  setUp(() {
    auth = FakeAuthService(users: {'a@b.com': 'secret1'});
    controller = AuthController(auth);
    notifications = 0;
    controller.addListener(() => notifications++);
  });

  tearDown(() async {
    controller.dispose();
    await auth.close();
  });

  test('is not ready before the first auth event', () {
    expect(controller.isReady, isFalse);
    expect(controller.isSignedIn, isFalse);
    expect(controller.uid, isNull);
  });

  test('follows signed out, then signed in, then signed out', () async {
    auth.emitAuthState(null);
    await pumpEventQueue();
    expect(controller.isReady, isTrue);
    expect(controller.isSignedIn, isFalse);
    expect(notifications, 1);

    await auth.signIn(email: 'a@b.com', password: 'secret1');
    await pumpEventQueue();
    expect(controller.isSignedIn, isTrue);
    expect(controller.uid, FakeAuthService.uidFor('a@b.com'));
    expect(notifications, 2);

    await controller.signOut();
    await pumpEventQueue();
    expect(auth.calls, contains('signOut'));
    expect(controller.isSignedIn, isFalse);
    expect(controller.uid, isNull);
    expect(notifications, 3);
  });

  test('a repeated state does not notify again', () async {
    auth.emitAuthState('u1');
    auth.emitAuthState('u1');
    await pumpEventQueue();
    expect(notifications, 1);
  });

  test('dispose stops listening', () async {
    final other = AuthController(auth);
    other.dispose();
    auth.emitAuthState('u1');
    await pumpEventQueue();
    expect(other.isReady, isFalse);
  });
}
