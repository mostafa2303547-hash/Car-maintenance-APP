import 'package:car_maintenance/core/services/auth_failure.dart';
import 'package:car_maintenance/core/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeUser extends Fake implements User {
  bool fail = false;

  @override
  Future<void> sendEmailVerification([
    ActionCodeSettings? actionCodeSettings,
  ]) async {
    if (fail) throw FirebaseAuthException(code: 'too-many-requests');
  }
}

class _FakeFirebaseAuth extends Fake implements FirebaseAuth {
  _FakeFirebaseAuth(this.currentUser);

  @override
  final User? currentUser;
}

void main() {
  test('mapCode maps every Firebase code the app handles', () {
    const expected = {
      'invalid-email': AuthFailureCode.invalidEmail,
      'wrong-password': AuthFailureCode.wrongCredentials,
      'user-not-found': AuthFailureCode.wrongCredentials,
      'invalid-credential': AuthFailureCode.wrongCredentials,
      'email-already-in-use': AuthFailureCode.emailAlreadyInUse,
      'weak-password': AuthFailureCode.weakPassword,
      'network-request-failed': AuthFailureCode.network,
      'too-many-requests': AuthFailureCode.tooManyRequests,
      'requires-recent-login': AuthFailureCode.requiresRecentLogin,
    };
    expected.forEach((code, result) {
      expect(AuthService.mapCode(code), result, reason: code);
    });
  });

  test('mapCode returns unknown for any other code', () {
    expect(
      AuthService.mapCode('operation-not-allowed'),
      AuthFailureCode.unknown,
    );
    expect(AuthService.mapCode(''), AuthFailureCode.unknown);
  });

  test('AuthFailure keeps its code', () {
    const failure = AuthFailure(AuthFailureCode.network);
    expect(failure.code, AuthFailureCode.network);
    expect(failure, isA<Exception>());
  });

  group('verificationEmailSentAt (resend countdown)', () {
    test('is null until an email is sent, then the send time', () async {
      var now = DateTime(2026, 12, 10, 9);
      final service = AuthService(
        _FakeFirebaseAuth(_FakeUser()),
        clock: () => now,
      );
      expect(service.verificationEmailSentAt, isNull);
      await service.sendEmailVerification();
      expect(service.verificationEmailSentAt, DateTime(2026, 12, 10, 9));
      now = now.add(const Duration(minutes: 2));
      await service.sendEmailVerification();
      expect(service.verificationEmailSentAt, DateTime(2026, 12, 10, 9, 2));
    });

    test('a refused send keeps the last time and reports why', () async {
      final user = _FakeUser()..fail = true;
      final service = AuthService(_FakeFirebaseAuth(user));
      await expectLater(
        service.sendEmailVerification(),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.code,
            'code',
            AuthFailureCode.tooManyRequests,
          ),
        ),
      );
      expect(service.verificationEmailSentAt, isNull);
    });

    test('signed out: fails without sending', () async {
      final service = AuthService(_FakeFirebaseAuth(null));
      await expectLater(
        service.sendEmailVerification(),
        throwsA(isA<AuthFailure>()),
      );
      expect(service.verificationEmailSentAt, isNull);
    });
  });
}
