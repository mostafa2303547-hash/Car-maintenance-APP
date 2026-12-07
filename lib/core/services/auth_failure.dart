/// Why a sign in, sign up or other login action failed. Views turn the code
/// into a translated message.
enum AuthFailureCode {
  invalidEmail,
  wrongCredentials,
  emailAlreadyInUse,
  weakPassword,
  network,
  tooManyRequests,
  requiresRecentLogin,
  unknown,
}

/// Thrown by `AuthService` instead of Firebase's own exception, so the rest
/// of the app never depends on Firebase error strings.
class AuthFailure implements Exception {
  const AuthFailure(this.code);

  final AuthFailureCode code;

  @override
  String toString() => 'AuthFailure(${code.name})';
}
