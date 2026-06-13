// Placeholder for a generic auth service abstraction layer.
// Currently the app uses FirebaseAuthService directly for all auth operations
// (login, logout, change password).
//
// This file would be useful if the project ever needs to:
//   - Switch from Firebase Auth to a custom backend JWT system
//   - Support Google / OTP sign-in as additional methods
//   - Abstract auth so unit tests can use a mock implementation
//
// Example future structure:
//   abstract class AuthService {
//     Future<void> login(String email, String password);
//     Future<void> logout();
//     Stream<User?> get authStateChanges;
//   }
//
//   // Firebase implementation used today
//   class FirebaseAuthServiceImpl implements AuthService { ... }
