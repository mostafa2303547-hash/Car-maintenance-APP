/// Checks for the auth forms. Each returns null when the value is valid,
/// otherwise the ARB key of the message to show, for example
/// 'errorEmailInvalid'. The view looks the key up in AppLocalizations.
library;

const errorFieldRequired = 'errorFieldRequired';
const errorEmailInvalid = 'errorEmailInvalid';
const errorPasswordShort = 'errorPasswordShort';
const errorPasswordsDontMatch = 'errorPasswordsDontMatch';

/// Firebase's own minimum password length.
const minPasswordLength = 6;

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Spaces around the email are ignored.
String? validateEmail(String? email) {
  final value = email?.trim() ?? '';
  if (value.isEmpty) return errorFieldRequired;
  if (!_emailPattern.hasMatch(value)) return errorEmailInvalid;
  return null;
}

String? validatePassword(String? password) {
  final value = password ?? '';
  if (value.isEmpty) return errorFieldRequired;
  if (value.length < minPasswordLength) return errorPasswordShort;
  return null;
}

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
