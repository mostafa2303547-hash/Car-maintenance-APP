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
      expect(validatePassword('Abc!567'), errorPasswordShort);
      expect(validatePassword('Abc!5678'), isNull);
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
      expect(validatePassword('Password12!', commonPasswords: common), isNull);
    });

    test('refuses one character repeated', () {
      expect(validatePassword('aaaaaaaa'), errorPasswordRepeated);
      expect(validatePassword('AAAAaaaa'), errorPasswordRepeated);
      expect(validatePassword('11111111'), errorPasswordRepeated);
      expect(validatePassword('aaaaaaab'), errorPasswordMix);
      expect(validatePassword('aaaaaaB1!'), isNull);
    });

    test('refuses straight runs up and down', () {
      expect(validatePassword('abcdefgh'), errorPasswordSequence);
      expect(validatePassword('HGFEDCBA'), errorPasswordSequence);
      expect(validatePassword('12345678'), errorPasswordSequence);
      expect(validatePassword('87654321'), errorPasswordSequence);
      expect(validatePassword('Abcdefgi!1'), isNull);
      expect(validatePassword('1234Abc!'), isNull);
    });

    test('refuses the email name inside the password', () {
      expect(
        validatePassword('my eyad pass', email: 'Eyad@b.com'),
        errorPasswordHasEmail,
      );
      // Too short an email name to matter.
      expect(validatePassword('My ab passw0rd', email: 'ab@b.com'), isNull);
      expect(validatePassword('Blue river 9!', email: 'eyad@b.com'), isNull);
    });

    test(
      'allows 8 to 64 characters with English letters, symbols and spaces',
      () {
        expect(kMaxPasswordLength, 64);
        expect(validatePassword('x' * 60 + 'Yz1!'), isNull);
        expect(validatePassword('x' * 61 + 'Yz1!'), errorPasswordLong);
        expect(
          validatePassword(r'Blue tiger 7 !@#$%^&*()_+-=[]{};:,.<>/?~'),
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

  group('validatePassword needs all four kinds of character', () {
    test('each missing kind is refused', () {
      // Missing uppercase, lowercase, number, symbol in turn.
      expect(validatePassword('blue tiger 7!'), errorPasswordMix);
      expect(validatePassword('BLUE TIGER 7!'), errorPasswordMix);
      expect(validatePassword('BlueTiger!!'), errorPasswordMix);
      expect(validatePassword('BlueTiger77'), errorPasswordMix);
      // Only one kind, or two.
      expect(validatePassword('bluetigerriver'), errorPasswordMix);
      expect(validatePassword('BlueTigerRiver'), errorPasswordMix);
    });

    test('all four present passes', () {
      expect(validatePassword('BlueTiger7!'), isNull);
      expect(validatePassword('b1G#rivers'), isNull);
    });

    test('a space counts as the symbol', () {
      expect(validatePassword('Blue tiger 7'), isNull);
    });

    test('the more specific error shows first', () {
      expect(validatePassword('abcdefgh'), errorPasswordSequence);
      expect(validatePassword('short'), errorPasswordShort);
      expect(validatePassword('سيارة زرقاء'), errorPasswordCharacters);
    });

    test('passwordKinds sorts each character', () {
      expect(passwordKinds('aB3!'), PasswordCharKind.values.toSet());
      expect(passwordKinds('abc'), {PasswordCharKind.lowercase});
      expect(passwordKinds(' '), {PasswordCharKind.symbol});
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
