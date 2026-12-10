import 'package:firebase_auth/firebase_auth.dart';

import 'auth_failure.dart';

/// The only code that talks to Firebase Authentication (email and password).
/// Every method throws [AuthFailure] instead of [FirebaseAuthException].
class AuthService {
  AuthService(this._auth, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final FirebaseAuth _auth;
  final DateTime Function() _clock;
  DateTime? _verificationEmailSentAt;

  /// When this app run last sent a verification email (sign up or resend),
  /// or null. The Verify email screen counts its resend wait from it, so
  /// leaving and reopening the screen does not restart the wait.
  DateTime? get verificationEmailSentAt => _verificationEmailSentAt;

  /// The signed-in user's uid, or null when signed out. Emits the current
  /// state first.
  Stream<String?> authStateChanges() =>
      _auth.authStateChanges().map((user) => user?.uid);

  String? get currentUid => _auth.currentUser?.uid;

  String? get currentEmail => _auth.currentUser?.email;

  /// True once the user opened the link in the verification email (as of
  /// the last sign in or [reloadEmailVerified]).
  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  /// Sends Firebase's verification email to the signed-in user.
  Future<void> sendEmailVerification() {
    return _guard(() async {
      final user = _auth.currentUser;
      if (user == null) throw const AuthFailure(AuthFailureCode.unknown);
      await user.sendEmailVerification();
      _verificationEmailSentAt = _clock();
    });
  }

  /// Asks Firebase again whether the email is verified (the app only learns
  /// it after a reload).
  Future<bool> reloadEmailVerified() {
    return _guard(() async {
      final user = _auth.currentUser;
      if (user == null) return false;
      await user.reload();
      return _auth.currentUser?.emailVerified ?? false;
    });
  }

  /// Creates the login, signs in and sends the verification email.
  /// Returns the new uid. If only the email fails, the account still
  /// exists: the Verify email screen can send it again.
  Future<String> signUp({required String email, required String password}) {
    return _guard(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user == null) throw const AuthFailure(AuthFailureCode.unknown);
      try {
        await user.sendEmailVerification();
        _verificationEmailSentAt = _clock();
      } on FirebaseAuthException catch (_) {
        // Resent from the Verify email screen.
      }
      return user.uid;
    });
  }

  Future<void> signIn({required String email, required String password}) {
    return _guard(
      () => _auth.signInWithEmailAndPassword(email: email, password: password),
    );
  }

  /// Succeeds for an unknown email too, so the screen shows the same
  /// message whether or not the account exists.
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return;
      throw AuthFailure(mapCode(e.code));
    }
  }

  Future<void> signOut() => _guard(_auth.signOut);

  /// Asks for the password again before a sensitive action such as
  /// deleting the account.
  Future<void> reauthenticate(String password) {
    return _guard(() async {
      final user = _auth.currentUser;
      final email = user?.email;
      if (user == null || email == null) {
        throw const AuthFailure(AuthFailureCode.unknown);
      }
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
    });
  }

  /// Deletes the login only. The user's Firestore data is deleted by the
  /// repositories.
  Future<void> deleteLogin() {
    return _guard(() async {
      final user = _auth.currentUser;
      if (user == null) throw const AuthFailure(AuthFailureCode.unknown);
      await user.delete();
    });
  }

  /// Firebase's error code to the app's [AuthFailureCode].
  static AuthFailureCode mapCode(String code) {
    switch (code) {
      case 'invalid-email':
        return AuthFailureCode.invalidEmail;
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-credential':
        return AuthFailureCode.wrongCredentials;
      case 'email-already-in-use':
        return AuthFailureCode.emailAlreadyInUse;
      case 'weak-password':
        return AuthFailureCode.weakPassword;
      case 'network-request-failed':
        return AuthFailureCode.network;
      case 'too-many-requests':
        return AuthFailureCode.tooManyRequests;
      case 'requires-recent-login':
        return AuthFailureCode.requiresRecentLogin;
      default:
        return AuthFailureCode.unknown;
    }
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(mapCode(e.code));
    }
  }
}
