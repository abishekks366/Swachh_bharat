// Wraps Firebase Authentication for email/password sign-in.
// All Firebase-specific error codes are mapped to user-friendly messages.
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Expose the currently signed-in user (null if not logged in)
  User? get currentUser => _auth.currentUser;

  // Stream that emits whenever auth state changes (login / logout)
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with email + password; throws a readable string on failure
  Future<UserCredential> login(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleError(e);
    }
  }

  // Sign out the current user
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Re-authenticate then update the password.
  // Re-authentication is required by Firebase before sensitive operations.
  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw 'No user logged in';

      // Build credential from the current email + old password
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleError(e);
    }
  }

  // Convert FirebaseAuthException error codes into plain-English messages
  String _handleError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':    return 'No user found with this email';
      case 'wrong-password':    return 'Incorrect password';
      case 'invalid-email':     return 'Invalid email address';
      case 'user-disabled':     return 'This account has been disabled';
      case 'too-many-requests': return 'Too many attempts. Try again later';
      default:                  return e.message ?? 'Authentication failed';
    }
  }
}
