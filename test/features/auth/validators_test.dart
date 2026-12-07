import 'package:car_maintenance/features/auth/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateEmail', () {
    test('accepts valid emails, ignoring spaces around them', () {
      expect(validateEmail('a@b.com'), isNull);
      expect(validateEmail('first.last+tag@mail.example.eg'), isNull);
      expect(validateEmail('  a@b.com  '), isNull);
    });

    test('rejects empty and invalid emails', () {
      expect(validateEmail(''), errorFieldRequired);
      expect(validateEmail('   '), errorFieldRequired);
      expect(validateEmail(null), errorFieldRequired);
      expect(validateEmail('ab.com'), errorEmailInvalid);
      expect(validateEmail('a@b'), errorEmailInvalid);
      expect(validateEmail('a b@c.com'), errorEmailInvalid);
      expect(validateEmail('a@@b.com'), errorEmailInvalid);
      expect(validateEmail('@b.com'), errorEmailInvalid);
    });
  });

  group('validatePassword', () {
    test('needs at least 8 characters', () {
      expect(kMinPasswordLength, 8);
      expect(validatePassword('1234567'), errorPasswordShort);
      expect(validatePassword('12345678'), isNull);
    });

    test('is required', () {
      expect(validatePassword(''), errorFieldRequired);
      expect(validatePassword(null), errorFieldRequired);
    });
  });

  group('validateConfirmPassword', () {
    test('must match the password', () {
      expect(validateConfirmPassword('secret1', 'secret1'), isNull);
      expect(
        validateConfirmPassword('secret1', 'secret2'),
        errorPasswordsDontMatch,
      );
    });

    test('is required', () {
      expect(validateConfirmPassword('secret1', ''), errorFieldRequired);
    });
  });

  test('validateName is required', () {
    expect(validateName('Eyad'), isNull);
    expect(validateName('  '), errorFieldRequired);
  });
}
