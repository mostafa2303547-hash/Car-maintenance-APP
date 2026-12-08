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
    expect(level('سيارة زرقاء'), PasswordStrength.weak);
    expect(level('my eyad pass', email: 'eyad@b.com'), PasswordStrength.weak);
  });

  test('an accepted password is at least fair', () {
    expect(level('bluetige'), PasswordStrength.fair);
  });

  test('symbols, numbers and uppercase raise it at the same length', () {
    // 11 characters each: lowercase only is fair, adding a number and a
    // symbol makes it good.
    expect(level('bluetigerri'), PasswordStrength.fair);
    expect(level('bluetige!r1'), PasswordStrength.good);
    final plain = scorePassword('bluetigerri').bits;
    final upper = scorePassword('Bluetigerri').bits;
    final mixed = scorePassword('Bluetige!r1').bits;
    expect(upper, greaterThan(plain));
    expect(mixed, greaterThan(upper));
  });

  test('length raises it too', () {
    expect(level('bluetigerriver'), PasswordStrength.good);
    expect(level('blue tiger river sea'), PasswordStrength.strong);
    expect(level('Bluetigerriv3r!'), PasswordStrength.strong);
  });

  test('bits are length times log2 of the kinds pool', () {
    // 8 lowercase: 8 x log2(26) = 37.6.
    expect(scorePassword('bluetige').bits, closeTo(37.6, 0.1));
    // 10 with all four kinds: 10 x log2(95) = 65.7.
    expect(scorePassword('Blue!tig3x').bits, closeTo(65.7, 0.1));
    expect(scorePassword('short').bits, 0);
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
}
