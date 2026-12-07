/// Checks for the auth forms. Each returns null when the value is valid,
/// otherwise the ARB key of the message to show, for example
/// 'errorEmailInvalid'. The view looks the key up in AppLocalizations.
library;

const errorFieldRequired = 'errorFieldRequired';
const errorEmailInvalid = 'errorEmailInvalid';
const errorPasswordShort = 'errorPasswordShort';
const errorPasswordsDontMatch = 'errorPasswordsDontMatch';

/// The shortest password allowed on sign up: 8, the minimum NIST
/// recommends (Firebase itself accepts 6). Also shown in the helper text.
const kMinPasswordLength = 8;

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
  if (value.length < kMinPasswordLength) return errorPasswordShort;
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

/// The error to show when the user leaves a field, given the field's
/// [value], the error it shows now and the [error] its validator returns.
/// Forms validate on leaving a field and on submit, never on each
/// keystroke; an empty field that shows no error yet stays quiet until
/// submit, so tabbing through the form does not flag every field.
String? errorOnLeave(String value, String? currentError, String? error) {
  if (value.trim().isEmpty && currentError == null) return null;
  return error;
}
