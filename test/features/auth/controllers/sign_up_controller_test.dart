import 'dart:async';

import 'package:car_maintenance/core/services/auth_failure.dart';
import 'package:car_maintenance/features/auth/controllers/auth_form_status.dart';
import 'package:car_maintenance/features/auth/controllers/sign_up_controller.dart';
import 'package:car_maintenance/features/auth/validators.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_auth_service.dart';
import '../../../fakes/fake_user_repository.dart';

void main() {
  late FakeAuthService auth;
  late FakeUserRepository users;
  late List<String> repositoryUids;
  late SignUpController controller;

  setUp(() {
    auth = FakeAuthService(users: {'taken@b.com': 'secret12'});
    users = FakeUserRepository();
    repositoryUids = [];
    controller = SignUpController(auth, (uid) {
      repositoryUids.add(uid);
      return users;
    });
  });

  tearDown(() => auth.close());

  Future<bool> submit({
    String name = 'Eyad',
    String email = 'new@b.com',
    String password = 'secret12',
    String? confirm,
    String languageCode = 'ar',
  }) {
    return controller.submit(
      name: name,
      email: email,
      password: password,
      confirm: confirm ?? password,
      languageCode: languageCode,
    );
  }

  test('success saves the AppUser with the right fields', () async {
    expect(await submit(name: ' Eyad ', email: ' new@b.com '), isTrue);
    expect(controller.status, AuthFormStatus.success);

    final uid = FakeAuthService.uidFor('new@b.com');
    expect(repositoryUids, [uid]);
    expect(users.savedUsers, hasLength(1));
    final saved = users.savedUsers.single;
    expect(saved.id, uid);
    expect(saved.name, 'Eyad');
    expect(saved.email, 'new@b.com');
    expect(saved.language, 'ar');
    expect(saved.notificationsEnabled, isTrue);
    expect(saved.selectedCarId, isNull);
  });

  test('email already in use saves nothing', () async {
    expect(await submit(email: 'taken@b.com'), isFalse);
    expect(controller.status, AuthFormStatus.error);
    expect(controller.error, AuthFailureCode.emailAlreadyInUse);
    expect(users.savedUsers, isEmpty);
    expect(repositoryUids, isEmpty);
  });

  test('a password mismatch is rejected before calling the service', () async {
    expect(await submit(confirm: 'secret2'), isFalse);
    expect(controller.confirmError, errorPasswordsDontMatch);
    expect(controller.status, AuthFormStatus.idle);
    expect(auth.calls, isEmpty);
    expect(users.savedUsers, isEmpty);
  });

  test('every field is checked', () async {
    expect(
      await submit(name: '', email: 'bad', password: '123', confirm: ''),
      isFalse,
    );
    expect(controller.nameError, errorFieldRequired);
    expect(controller.emailError, errorEmailInvalid);
    expect(controller.passwordError, errorPasswordShort);
    expect(controller.confirmError, errorFieldRequired);
    expect(auth.calls, isEmpty);
  });

  test('ignores a second submit while loading', () async {
    auth.gate = Completer<void>();
    final first = submit();
    expect(controller.isLoading, isTrue);
    expect(await submit(), isFalse);
    auth.gate!.complete();
    expect(await first, isTrue);
    expect(auth.calls, ['signUp']);
    expect(users.savedUsers, hasLength(1));
  });

  test('a 7-character password is too short', () async {
    expect(await submit(password: 'secret1'), isFalse);
    expect(controller.passwordError, errorPasswordShort);
    expect(auth.calls, isEmpty);
  });

  test('leaving fields checks them one by one', () {
    controller.checkName('');
    expect(controller.nameError, isNull);
    controller.checkEmail('bad');
    expect(controller.emailError, errorEmailInvalid);
    controller.checkPassword('short', '');
    expect(controller.passwordError, errorPasswordShort);
    expect(controller.confirmError, isNull);
    controller.checkConfirm('short', 'other');
    expect(controller.confirmError, errorPasswordsDontMatch);
    // Fixing the password to match clears the confirm error too.
    controller.checkPassword('other123', 'other123');
    expect(controller.passwordError, isNull);
    expect(controller.confirmError, isNull);
  });
}
