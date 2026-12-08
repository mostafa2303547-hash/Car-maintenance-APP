import 'package:car_maintenance/features/auth/password_strength.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PasswordStrength level(String password, {String email = ''}) => scorePassword(
    password,
    email: email,
    commonPasswords: const {'password1'},
  ).strength;

  test('a refused password is always weak', () {
    expect(level('short'), PasswordStrength.weak);
    expect(level('Password1'), PasswordStrength.weak);
    expect(level('12345678'), PasswordStrength.weak);
    expect(level('my eyad pass', email: 'eyad@b.com'), PasswordStrength.weak);
  });

  test('levels grow with length and mix', () {
    expect(level('bluetige'), PasswordStrength.fair);
    expect(level('Bluetig3'), PasswordStrength.good);
    // Under 12 characters it stops at good, even with every kind.
    expect(level('Blue!tig3'), PasswordStrength.good);
    expect(level('bluetigerriver'), PasswordStrength.good);
    expect(level('Bluetigerriv3r'), PasswordStrength.strong);
    expect(level('blue tiger river sea'), PasswordStrength.strong);
  });

  test('the mix lists what is present and what is missing', () {
    final result = scorePassword('blue tiger 2');
    expect(result.kinds, {
      PasswordCharKind.lowercase,
      PasswordCharKind.symbol,
      PasswordCharKind.number,
    });
    expect(result.missingKinds, [PasswordCharKind.uppercase]);
    expect(result.suggestLonger, isFalse);
    expect(scorePassword('bluetige').suggestLonger, isTrue);
  });

  test('Arabic letters count as letters, Arabic digits as numbers', () {
    expect(passwordKinds('سيارة٢'), {
      PasswordCharKind.lowercase,
      PasswordCharKind.number,
    });
  });
}
