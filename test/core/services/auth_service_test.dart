import 'package:car_maintenance/core/services/auth_failure.dart';
import 'package:car_maintenance/core/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
