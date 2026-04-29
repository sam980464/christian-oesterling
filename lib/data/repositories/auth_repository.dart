import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/app_collections.dart';
import '../../core/errors/app_exception.dart';
import '../../domain/repositories/i_auth_repository.dart';

class AuthRepository implements IAuthRepository {
  AuthRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<User?> register({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      final cleanEmail = email.trim().toLowerCase();
      final cleanPassword = password.trim();
      final cleanUsername = username.trim();

      final credential = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: cleanPassword,
      );

      final user = credential.user;
      if (user != null) {
        await user.updateDisplayName(cleanUsername);
        await user.reload();
        await _firestore.collection(AppCollections.users).doc(user.uid).set({
          'username': cleanUsername,
          'email': cleanEmail,
          'coins': 0,
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      return _auth.currentUser;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          throw const AuthException('This email is already registered. Please log in.');
        case 'invalid-email':
          throw const AuthException('The email address looks invalid.');
        case 'weak-password':
          throw const AuthException('Password should be at least 6 characters.');
        default:
          throw AuthException(e.message ?? 'Registration failed. Please try again.');
      }
    }
  }

  @override
  Future<User?> login({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // Migration: add 'role' field for existing users who don't have it yet
      final uid = credential.user?.uid;
      if (uid != null) {
        final doc = await _firestore
            .collection(AppCollections.users)
            .doc(uid)
            .get();
        if (doc.exists && !(doc.data()?.containsKey('role') ?? false)) {
          await _firestore
              .collection(AppCollections.users)
              .doc(uid)
              .update({'role': 'user'});
        }
      }

      return credential.user;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          throw const AuthException('No account found with this email.');
        case 'wrong-password':
        case 'invalid-credential':
          throw const AuthException('Incorrect email or password. Please try again.');
        default:
          throw AuthException(e.message ?? 'Login failed. Please try again.');
      }
    }
  }

  @override
  Future<void> logout() => _auth.signOut();

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<String> getUsername() async {
    final user = _auth.currentUser;
    if (user == null) return 'Guest';
    try {
      final doc = await _firestore
          .collection(AppCollections.users)
          .doc(user.uid)
          .get();
      return doc.data()?['username'] ?? 'Guest';
    } catch (e) {
      debugPrint('Error fetching username: $e');
      return 'Guest';
    }
  }

  @override
  Future<String?> getUserId() async => _auth.currentUser?.uid;

  @override
  Future<bool> isUsernameTaken(String username) async {
    final result = await _firestore
        .collection(AppCollections.users)
        .where('username', isEqualTo: username.trim())
        .limit(1)
        .get();
    return result.docs.isNotEmpty;
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('User not logged in');

    final uid = user.uid;
    final username = (await getUsername()).trim();
    if (username.isEmpty) throw const AuthException('Username not found');

    final influencers = await _firestore
        .collection(AppCollections.influencers)
        .where('createdBy', isEqualTo: username)
        .get();
    for (final doc in influencers.docs) {
      await doc.reference.update({
        'isActive': false,
        'deletedAt': FieldValue.serverTimestamp(),
      });
    }

    final playlists = await _firestore
        .collection(AppCollections.playlists)
        .where('createdBy', isEqualTo: username)
        .get();
    for (final doc in playlists.docs) {
      await doc.reference.update({
        'isActive': false,
        'deletedAt': FieldValue.serverTimestamp(),
      });
    }

    await _firestore.collection(AppCollections.users).doc(uid).delete();
    await user.delete();
  }

  @override
  Future<void> reauthenticateAndDelete(String password) async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('User not logged in');

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
    await deleteAccount();
  }

  @override
  Future<void> updateEmailAcrossFirestore(String uid, String newEmail) async {
    final batch = _firestore.batch();

    batch.update(
      _firestore.collection(AppCollections.users).doc(uid),
      {'email': newEmail},
    );

    final playlists = await _firestore
        .collection(AppCollections.playlists)
        .where('ownerUid', isEqualTo: uid)
        .get();
    for (final doc in playlists.docs) {
      if (doc.data().containsKey('email')) {
        batch.update(doc.reference, {'email': newEmail});
      }
    }

    final influencers = await _firestore
        .collection(AppCollections.influencers)
        .where('ownerUid', isEqualTo: uid)
        .get();
    for (final doc in influencers.docs) {
      if (doc.data().containsKey('email')) {
        batch.update(doc.reference, {'email': newEmail});
      }
    }

    await batch.commit();
  }

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  @override
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore
          .collection(AppCollections.users)
          .doc(uid)
          .get();
      return doc.data();
    } catch (e) {
      debugPrint('getUserData failed: $e');
      return null;
    }
  }

  @override
  Future<void> saveUserField(String uid, String key, dynamic value) async {
    await _firestore
        .collection(AppCollections.users)
        .doc(uid)
        .set({key: value}, SetOptions(merge: true));
  }

  @override
  Future<void> changeEmail({
    required String currentPassword,
    required String newEmail,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AuthException('No authenticated user found.');
    }
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.verifyBeforeUpdateEmail(newEmail.trim());
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AuthException('No authenticated user found.');
    }
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword.trim());
  }
}
