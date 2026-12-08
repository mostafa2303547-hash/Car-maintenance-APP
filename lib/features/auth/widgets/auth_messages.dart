import '../../../core/services/auth_failure.dart';
import '../../../l10n/app_localizations.dart';
import '../validators.dart' as keys;

/// Turns the auth controllers' error keys and codes into translated text,
/// so the views never hard-code a message.
extension AuthMessages on AppLocalizations {
  /// A field error key from validators.dart; null stays null.
  String? fieldError(String? key) {
    return switch (key) {
      null => null,
      keys.errorFieldRequired => errorFieldRequired,
      keys.errorEmailInvalid => errorEmailInvalid,
      keys.errorPasswordShort => errorPasswordShort(keys.kMinPasswordLength),
      keys.errorPasswordsDontMatch => errorPasswordsDontMatch,
      keys.errorPasswordLong => errorPasswordLong(keys.kMaxPasswordLength),
      keys.errorPasswordCharacters => errorPasswordCharacters,
      keys.errorPasswordMix => errorPasswordMix,
      keys.errorPasswordCommon => errorPasswordCommon,
      keys.errorPasswordRepeated => errorPasswordRepeated,
      keys.errorPasswordSequence => errorPasswordSequence,
      keys.errorPasswordHasEmail => errorPasswordHasEmail,
      _ => authErrorUnknown,
    };
  }

  String authFailure(AuthFailureCode code) {
    return switch (code) {
      AuthFailureCode.invalidEmail => authErrorInvalidEmail,
      AuthFailureCode.wrongCredentials => authErrorWrongCredentials,
      AuthFailureCode.emailAlreadyInUse => authErrorEmailInUse,
      AuthFailureCode.weakPassword => authErrorWeakPassword,
      AuthFailureCode.network => authErrorNetwork,
      AuthFailureCode.tooManyRequests => authErrorTooManyRequests,
      AuthFailureCode.requiresRecentLogin => authErrorRequiresRecentLogin,
      AuthFailureCode.unknown => authErrorUnknown,
    };
  }
}
