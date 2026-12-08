/// The strength meter under the password field on sign up. It only guides
/// the user: validators.dart decides what is refused.
library;

import 'validators.dart';

enum PasswordStrength { weak, fair, good, strong }

/// The kinds of character the meter suggests mixing. None is required.
enum PasswordCharKind { uppercase, lowercase, number, symbol }

/// A password's score and what would make it stronger.
class PasswordStrengthResult {
  const PasswordStrengthResult({
    required this.strength,
    required this.kinds,
    required this.length,
  });

  final PasswordStrength strength;

  /// The kinds of character the password already has.
  final Set<PasswordCharKind> kinds;

  /// Its length in characters.
  final int length;

  /// The kinds it does not have yet, in a fixed order.
  List<PasswordCharKind> get missingKinds => [
    for (final kind in PasswordCharKind.values)
      if (!kinds.contains(kind)) kind,
  ];

  /// True when a longer password is the best next step.
  bool get suggestLonger => length < kStrongPasswordLength;
}

/// From this length a password can be strong.
const kStrongPasswordLength = 12;

/// Arabic letters and other non-Latin letters count as lowercase letters;
/// Arabic-Indic digits count as numbers; anything else that is not a
/// letter or digit, spaces included, is a symbol.
Set<PasswordCharKind> passwordKinds(String password) {
  final kinds = <PasswordCharKind>{};
  for (final rune in password.runes) {
    final char = String.fromCharCode(rune);
    if (rune >= 0x41 && rune <= 0x5a) {
      kinds.add(PasswordCharKind.uppercase);
    } else if (rune >= 0x61 && rune <= 0x7a) {
      kinds.add(PasswordCharKind.lowercase);
    } else if ((rune >= 0x30 && rune <= 0x39) ||
        (rune >= 0x660 && rune <= 0x669) ||
        (rune >= 0x6f0 && rune <= 0x6f9)) {
      kinds.add(PasswordCharKind.number);
    } else if (char.toLowerCase() != char.toUpperCase() ||
        (rune >= 0x600 && rune <= 0x6ff) ||
        (rune >= 0x750 && rune <= 0x77f)) {
      kinds.add(PasswordCharKind.lowercase);
    } else {
      kinds.add(PasswordCharKind.symbol);
    }
  }
  return kinds;
}

/// Scores [password]. A password the validator refuses is always weak.
/// Otherwise it starts at fair and gains a level for 12+ characters, for
/// 16+ characters, and for mixing 3 or more kinds; below 12 characters it
/// stops at good.
PasswordStrengthResult scorePassword(
  String password, {
  String email = '',
  Set<String> commonPasswords = const {},
}) {
  final kinds = passwordKinds(password);
  final length = password.runes.length;
  final refused =
      validatePassword(
        password,
        email: email,
        commonPasswords: commonPasswords,
      ) !=
      null;
  var level = 0;
  if (!refused) {
    level = 1;
    if (length >= kStrongPasswordLength) level++;
    if (length >= 16) level++;
    if (kinds.length >= 3) level++;
    final cap = length >= kStrongPasswordLength ? 3 : 2;
    if (level > cap) level = cap;
  }
  return PasswordStrengthResult(
    strength: PasswordStrength.values[level],
    kinds: kinds,
    length: length,
  );
}
