import 'package:flutter/foundation.dart';

import '../../../core/data/user_repository.dart';
import '../../../core/services/auth_failure.dart';
import '../../../core/services/auth_service.dart';

/// ARB keys of the field messages.
const errorDeletePhrase = 'errorDeletePhrase';
const errorFieldRequired = 'errorFieldRequired';

/// The phrases that confirm, in English and Arabic.
const kDeletePhraseEn = 'delete my account';
const kDeletePhraseAr = 'احذف حسابي';

/// Why deleting the account stopped.
enum DeleteAccountFailure {
  /// The password is wrong.
  wrongPassword,

  /// Firestore could not be reached: nothing was deleted.
  offline,

  /// The data is gone but Firebase refused to delete the login.
  login,

  /// Firebase is blocking attempts for a while.
  tooManyRequests,
}

/// Delete account (More): the user types the confirmation phrase and their
/// password. Then, in this order: sign in again with the password (Firebase
/// asks for a recent login before deleting), delete all their Firestore
/// data, and delete the login, which signs them out.
class DeleteAccountController extends ChangeNotifier {
  DeleteAccountController(this._authService, this._users);

  final AuthService _authService;
  final UserRepository _users;

  bool _loading = false;
  String? _phraseError;
  String? _passwordError;
  DeleteAccountFailure? _failure;

  bool get isLoading => _loading;
  String? get phraseError => _phraseError;
  String? get passwordError => _passwordError;
  DeleteAccountFailure? get failure => _failure;

  /// True for either phrase, ignoring case and spaces around it.
  static bool phraseMatches(String text) {
    final value = text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    return value == kDeletePhraseEn || value == kDeletePhraseAr;
  }

  /// Returns true when the account is gone.
  Future<bool> submit({
    required String phrase,
    required String password,
  }) async {
    if (_loading) return false;
    _phraseError = phraseMatches(phrase) ? null : errorDeletePhrase;
    _passwordError = password.isEmpty ? errorFieldRequired : null;
    _failure = null;
    if (_phraseError != null || _passwordError != null) {
      notifyListeners();
      return false;
    }
    _loading = true;
    notifyListeners();
    try {
      try {
        await _authService.reauthenticate(password);
      } on AuthFailure catch (failure) {
        _failure = switch (failure.code) {
          AuthFailureCode.wrongCredentials =>
            DeleteAccountFailure.wrongPassword,
          AuthFailureCode.tooManyRequests =>
            DeleteAccountFailure.tooManyRequests,
          _ => DeleteAccountFailure.offline,
        };
        return false;
      }
      try {
        await _users.deleteAccountData();
      } catch (_) {
        _failure = DeleteAccountFailure.offline;
        return false;
      }
      try {
        await _authService.deleteLogin();
      } on AuthFailure {
        _failure = DeleteAccountFailure.login;
        return false;
      }
      return true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
