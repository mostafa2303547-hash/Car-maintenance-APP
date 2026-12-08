import 'package:car_maintenance/features/auth/password_strength.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PasswordStrength level(String password, {String email = ''}) => scorePassword(
    password,
    email: email,
    commonPasswords: const {'password1!'},
  ).strength;

  test('a refused password is always weak', () {
    expect(level('short'), PasswordStrength.weak);
    expect(level('Password1!'), PasswordStrength.weak);
    expect(level('12345678'), PasswordStrength.weak);
    expect(level('سيارة زرقاء'), PasswordStrength.weak);
    expect(level('My eyad pass1', email: 'eyad@b.com'), PasswordStrength.weak);
  });

  test('a password missing a required kind is weak', () {
    expect(level('bluetigerriver'), PasswordStrength.weak);
    expect(level('Bluetige!rriver'), PasswordStrength.weak);
  });

  test('an accepted password is at least fair', () {
    // 8 characters, all four kinds: 8 x log2(95) = 52.6 bits.
    expect(level('Blue!ti9'), PasswordStrength.fair);
  });

  test('length raises it', () {
    expect(level('Blue!ti9'), PasswordStrength.fair);
    expect(level('Blue!tig3x'), PasswordStrength.good);
    expect(level('Bluetigerriv3r!'), PasswordStrength.strong);
  });

  test('more kinds raise the bits at the same length', () {
    final plain = scorePassword('bluetigerri').bits;
    final upper = scorePassword('Bluetigerri').bits;
    final mixed = scorePassword('Bluetige!r1').bits;
    // Refused ones score 0; the bits only count accepted passwords.
    expect(plain, 0);
    expect(upper, 0);
    expect(mixed, greaterThan(60));
  });

  test('bits are length times log2 of the kinds pool', () {
    // 10 with all four kinds: 10 x log2(95) = 65.7.
    expect(scorePassword('Blue!tig3x').bits, closeTo(65.7, 0.1));
    expect(scorePassword('short').bits, 0);
  });

  test('the checklist lists what is present and what is missing', () {
    final result = scorePassword('blue tiger 2');
    expect(result.kinds, {
      PasswordCharKind.lowercase,
      PasswordCharKind.symbol,
      PasswordCharKind.number,
    });
    expect(result.missingKinds, [PasswordCharKind.uppercase]);
    expect(result.suggestLonger, isFalse);
    expect(scorePassword('Blue!ti9').suggestLonger, isTrue);
  });
}
