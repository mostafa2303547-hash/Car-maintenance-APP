/// Checks for the auth forms. Each returns null when the value is valid,
/// otherwise the ARB key of the message to show, for example
/// 'errorEmailInvalid'. The view looks the key up in AppLocalizations.
library;

const errorFieldRequired = 'errorFieldRequired';
const errorEmailInvalid = 'errorEmailInvalid';
const errorPasswordShort = 'errorPasswordShort';
const errorPasswordsDontMatch = 'errorPasswordsDontMatch';
const errorPasswordLong = 'errorPasswordLong';
const errorPasswordCommon = 'errorPasswordCommon';
const errorPasswordRepeated = 'errorPasswordRepeated';
const errorPasswordSequence = 'errorPasswordSequence';
const errorPasswordHasEmail = 'errorPasswordHasEmail';
const errorPasswordCharacters = 'errorPasswordCharacters';
const errorPasswordMix = 'errorPasswordMix';

/// The shortest password allowed on sign up: 8, the minimum NIST
/// recommends (Firebase itself accepts 6). Also shown in the helper text.
const kMinPasswordLength = 8;

/// The longest password allowed, so long passphrases fit (OWASP asks for
/// at least 64).
const kMaxPasswordLength = 64;

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Spaces around the email are ignored.
String? validateEmail(String? email) {
  final value = email?.trim() ?? '';
  if (value.isEmpty) return errorFieldRequired;
  if (!_emailPattern.hasMatch(value)) return errorEmailInvalid;
  return null;
}

/// A new password (sign up). Allowed: English letters, numbers, symbols
/// and spaces (printable ASCII), [kMinPasswordLength] to
/// [kMaxPasswordLength] characters. Arabic letters and digits are refused:
/// the same password must be typed on any keyboard, and Firebase's reset
/// page and other devices may not offer the Arabic layout. It must have
/// all four [PasswordCharKind]s: an uppercase and a lowercase English
/// letter, a digit and a symbol (the team's rule; a space counts as a
/// symbol).
///
/// Refused, in this order: empty, too short, too long, other characters,
/// a password in [commonPasswords] (lowercase, compared ignoring case), one
/// repeated character, a straight run of letters or digits ("abcdefgh",
/// "87654321"), one that contains the name part of [email] (before the @,
/// when it has 3 or more characters), and last one missing a kind of
/// character, so the more specific message shows first.
String? validatePassword(
  String? password, {
  String email = '',
  Set<String> commonPasswords = const {},
}) {
  final value = password ?? '';
  if (value.isEmpty) return errorFieldRequired;
  final length = value.runes.length;
  if (length < kMinPasswordLength) return errorPasswordShort;
  if (length > kMaxPasswordLength) return errorPasswordLong;
  if (!isAllowedPasswordText(value)) return errorPasswordCharacters;
  final lower = value.toLowerCase();
  if (commonPasswords.contains(lower)) return errorPasswordCommon;
  if (isRepeatedCharacter(lower)) return errorPasswordRepeated;
  if (isStraightSequence(lower)) return errorPasswordSequence;
  final name = emailName(email);
  if (name.length >= 3 && lower.contains(name)) return errorPasswordHasEmail;
  if (passwordKinds(value).length < PasswordCharKind.values.length) {
    return errorPasswordMix;
  }
  return null;
}

/// The kinds of character a sign-up password must mix.
enum PasswordCharKind { uppercase, lowercase, number, symbol }

/// The kinds of character [password] has. Anything that is not an English
/// letter or a digit counts as a symbol, the space included.
Set<PasswordCharKind> passwordKinds(String password) {
  final kinds = <PasswordCharKind>{};
  for (final c in password.codeUnits) {
    if (c >= 0x41 && c <= 0x5a) {
      kinds.add(PasswordCharKind.uppercase);
    } else if (c >= 0x61 && c <= 0x7a) {
      kinds.add(PasswordCharKind.lowercase);
    } else if (_isAsciiDigit(c)) {
      kinds.add(PasswordCharKind.number);
    } else {
      kinds.add(PasswordCharKind.symbol);
    }
  }
  return kinds;
}

/// True when every character is printable ASCII: English letters, digits,
/// symbols and the space.
bool isAllowedPasswordText(String value) =>
    value.codeUnits.every((c) => c >= 0x20 && c <= 0x7e);

/// The part of [email] before the @, in lowercase and without spaces.
String emailName(String email) {
  final value = email.trim().toLowerCase();
  final at = value.indexOf('@');
  return at < 0 ? value : value.substring(0, at);
}

/// True when [value] is one character repeated ("aaaaaaaa").
bool isRepeatedCharacter(String value) {
  final runes = value.runes.toList();
  return runes.length > 1 && runes.every((rune) => rune == runes.first);
}

/// True when [value] is a straight run of letters a-z or digits 0-9, going
/// up or down by one each step ("abcdefgh", "87654321").
bool isStraightSequence(String value) {
  if (value.length < 3) return false;
  final codes = value.codeUnits;
  bool sameKind(int c) =>
      _isAsciiDigit(codes.first) ? _isAsciiDigit(c) : (c >= 0x61 && c <= 0x7a);
  if (!codes.every(sameKind)) return false;
  final step = codes[1] - codes[0];
  if (step != 1 && step != -1) return false;
  for (var i = 2; i < codes.length; i++) {
    if (codes[i] - codes[i - 1] != step) return false;
  }
  return true;
}

bool _isAsciiDigit(int c) => c >= 0x30 && c <= 0x39;

String? validateConfirmPassword(String? password, String? confirm) {
  final value = confirm ?? '';
  if (value.isEmpty) return errorFieldRequired;
  if (value != (password ?? '')) return errorPasswordsDontMatch;
  return null;
}

/// The user's name on sign up.
String? validateName(String? name) {
  if ((name?.trim() ?? '').isEmpty) return errorFieldRequired;
  return null;
}

/// The error to show when the user leaves a field, given the field's
/// [value], the error it shows now and the [error] its validator returns.
/// Forms validate on leaving a field and on submit, never on each
/// keystroke; an empty field that shows no error yet stays quiet until
/// submit, so tabbing through the form does not flag every field.
String? errorOnLeave(String value, String? currentError, String? error) {
  if (value.trim().isEmpty && currentError == null) return null;
  return error;
}
