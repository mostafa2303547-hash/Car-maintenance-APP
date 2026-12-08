/// The strength meter under the password field on sign up. It only guides
/// the user: validators.dart decides what is refused.
library;

import 'dart:math' as math;

import 'validators.dart';

export 'validators.dart' show PasswordCharKind, passwordKinds;

enum PasswordStrength { weak, fair, good, strong }

/// A password's score and what would make it stronger.
class PasswordStrengthResult {
  const PasswordStrengthResult({
    required this.strength,
    required this.kinds,
    required this.length,
    required this.bits,
  });

  final PasswordStrength strength;

  /// The kinds of character the password already has.
  final Set<PasswordCharKind> kinds;

  /// Its length in characters.
  final int length;

  /// The estimated guessing difficulty in bits (0 when refused).
  final double bits;

  /// The kinds it does not have yet, in a fixed order.
  List<PasswordCharKind> get missingKinds => [
    for (final kind in PasswordCharKind.values)
      if (!kinds.contains(kind)) kind,
  ];

  /// True when a longer password is the best next step.
  bool get suggestLonger => length < kStrongPasswordLength;
}

/// The length the tip suggests.
const kStrongPasswordLength = 12;

/// How many different characters each kind adds to the guessing space.
const _poolSize = {
  PasswordCharKind.lowercase: 26,
  PasswordCharKind.uppercase: 26,
  PasswordCharKind.number: 10,
  PasswordCharKind.symbol: 33,
};

/// Bits at which the meter moves up: below [kGoodBits] is fair, below
/// [kStrongBits] is good, from it on strong.
const kGoodBits = 60.0;
const kStrongBits = 80.0;

/// Scores [password] the usual way for a client meter: length times the
/// bits per character of the kinds it uses (log2 of 26, 26, 10 and 33).
/// So every extra character, and every new kind (an uppercase letter, a
/// number, a symbol), raises the bar. A password the validator refuses is
/// always weak; an accepted one is at least fair.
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
  final pool = kinds.fold(0, (sum, kind) => sum + _poolSize[kind]!);
  final bits = refused || pool == 0 ? 0.0 : length * math.log(pool) / math.ln2;
  final strength = refused
      ? PasswordStrength.weak
      : bits >= kStrongBits
      ? PasswordStrength.strong
      : bits >= kGoodBits
      ? PasswordStrength.good
      : PasswordStrength.fair;
  return PasswordStrengthResult(
    strength: strength,
    kinds: kinds,
    length: length,
    bits: bits,
  );
}
