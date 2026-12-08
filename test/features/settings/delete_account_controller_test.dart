import 'package:car_maintenance/core/services/auth_failure.dart';
import 'package:car_maintenance/features/settings/controllers/delete_account_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_auth_service.dart';
import '../../fakes/fake_user_repository.dart';

void main() {
  late FakeAuthService auth;
  late FakeUserRepository users;
  late DeleteAccountController controller;

  setUp(() async {
    auth = FakeAuthService(users: {'a@b.com': 'blue tiger river'});
    await auth.signIn(email: 'a@b.com', password: 'blue tiger river');
    auth.calls.clear();
    users = FakeUserRepository();
    controller = DeleteAccountController(auth, users);
  });

  tearDown(() => auth.close());

  test('the phrase matches in English or Arabic, ignoring case and spaces', () {
    expect(DeleteAccountController.phraseMatches('delete my account'), isTrue);
    expect(
      DeleteAccountController.phraseMatches('  Delete  My ACCOUNT '),
      isTrue,
    );
    expect(DeleteAccountController.phraseMatches('احذف حسابي'), isTrue);
    expect(DeleteAccountController.phraseMatches('delete account'), isFalse);
    expect(DeleteAccountController.phraseMatches(''), isFalse);
  });

  test('a wrong phrase or an empty password deletes nothing', () async {
    expect(await controller.submit(phrase: 'delete', password: ''), isFalse);
    expect(controller.phraseError, errorDeletePhrase);
    expect(controller.passwordError, errorFieldRequired);
    expect(auth.calls, isEmpty);
    expect(users.deletedAccountData, isFalse);
  });

  test('a wrong password deletes nothing', () async {
    expect(
      await controller.submit(
        phrase: 'delete my account',
        password: 'wrong password',
      ),
      isFalse,
    );
    expect(controller.failure, DeleteAccountFailure.wrongPassword);
    expect(users.deletedAccountData, isFalse);
    expect(auth.calls, ['reauthenticate']);
  });

  test('offline: the data is not deleted, so neither is the login', () async {
    users.deleteError = Exception('unavailable');
    expect(
      await controller.submit(
        phrase: 'delete my account',
        password: 'blue tiger river',
      ),
      isFalse,
    );
    expect(controller.failure, DeleteAccountFailure.offline);
    expect(auth.calls, ['reauthenticate']);
    expect(auth.users, contains('a@b.com'));
  });

  test('deletes in order: password check, all data, then the login', () async {
    expect(
      await controller.submit(
        phrase: 'احذف حسابي',
        password: 'blue tiger river',
      ),
      isTrue,
    );
    expect(users.deletedAccountData, isTrue);
    expect(auth.calls, ['reauthenticate', 'deleteLogin']);
    expect(auth.users, isNot(contains('a@b.com')));
    expect(auth.currentEmail, isNull);
    expect(controller.isLoading, isFalse);
  });

  test('a refused login delete is reported', () async {
    // The password check passes; Firebase then refuses the delete.
    final realDelete = auth;
    users = FakeUserRepository();
    controller = DeleteAccountController(realDelete, users);
    var call = 0;
    realDelete.onCall = (name) {
      if (name == 'deleteLogin' && call++ == 0) {
        throw const AuthFailure(AuthFailureCode.requiresRecentLogin);
      }
    };
    expect(
      await controller.submit(
        phrase: 'delete my account',
        password: 'blue tiger river',
      ),
      isFalse,
    );
    expect(controller.failure, DeleteAccountFailure.login);
  });
}
