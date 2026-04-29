import 'package:firebase_auth/firebase_auth.dart';

abstract interface class IAuthRepository {
  Future<User?> register({
    required String email,
    required String password,
    required String username,
  });

  Future<User?> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<void> sendPasswordResetEmail(String email);

  Future<String> getUsername();

  Future<String?> getUserId();

  Future<bool> isUsernameTaken(String username);

  Future<void> deleteAccount();

  Future<void> reauthenticateAndDelete(String password);

  Future<void> updateEmailAcrossFirestore(String uid, String newEmail);

  User? get currentUser;

  /// Firebase auth state changes stream.
  Stream<User?> authStateChanges();

  /// Returns the full user document data for [uid].
  Future<Map<String, dynamic>?> getUserData(String uid);

  /// Saves a single [key]/[value] pair to the user document (merge).
  Future<void> saveUserField(String uid, String key, dynamic value);

  /// Re-authenticates with [currentPassword] then sends a verification email
  /// to [newEmail] via Firebase's verifyBeforeUpdateEmail.
  Future<void> changeEmail({
    required String currentPassword,
    required String newEmail,
  });

  /// Re-authenticates with [currentPassword] then updates to [newPassword].
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
