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
      expect(validatePassword('1234567x'), isNull);
    });

    test('is required', () {
      expect(validatePassword(''), errorFieldRequired);
      expect(validatePassword(null), errorFieldRequired);
    });
  });

  group('validatePassword on sign up', () {
    const common = {'password1', 'qwerty123'};

    test('refuses a common password, ignoring case', () {
      expect(
        validatePassword('Password1', commonPasswords: common),
        errorPasswordCommon,
      );
      expect(
        validatePassword('QWERTY123', commonPasswords: common),
        errorPasswordCommon,
      );
      expect(validatePassword('Password12', commonPasswords: common), isNull);
    });

    test('refuses one character repeated', () {
      expect(validatePassword('aaaaaaaa'), errorPasswordRepeated);
      expect(validatePassword('AAAAaaaa'), errorPasswordRepeated);
      expect(validatePassword('11111111'), errorPasswordRepeated);
      expect(validatePassword('aaaaaaab'), isNull);
    });

    test('refuses straight runs up and down', () {
      expect(validatePassword('abcdefgh'), errorPasswordSequence);
      expect(validatePassword('HGFEDCBA'), errorPasswordSequence);
      expect(validatePassword('12345678'), errorPasswordSequence);
      expect(validatePassword('87654321'), errorPasswordSequence);
      expect(validatePassword('abcdefgi'), isNull);
      expect(validatePassword('1234abcd'), isNull);
    });

    test('refuses the email name inside the password', () {
      expect(
        validatePassword('my eyad pass', email: 'Eyad@b.com'),
        errorPasswordHasEmail,
      );
      // Too short an email name to matter.
      expect(validatePassword('my ab password', email: 'ab@b.com'), isNull);
      expect(validatePassword('blue river 9', email: 'eyad@b.com'), isNull);
    });

    test(
      'allows 8 to 64 characters with English letters, symbols and spaces',
      () {
        expect(kMaxPasswordLength, 64);
        expect(validatePassword('x' * 63 + 'y'), isNull);
        expect(validatePassword('x' * 64 + 'y'), errorPasswordLong);
        expect(
          validatePassword(r'Blue tiger !@#$%^&*()_+-=[]{};:,.<>/?~'),
          isNull,
        );
      },
    );

    test('refuses Arabic letters and digits and other non-English text', () {
      expect(validatePassword('سيارة زرقاء'), errorPasswordCharacters);
      expect(validatePassword('blue tiger ٢٠٢٦'), errorPasswordCharacters);
      expect(validatePassword('bluetigeré'), errorPasswordCharacters);
      expect(validatePassword('blue tiger 😀'), errorPasswordCharacters);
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
