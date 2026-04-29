import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/service_locator.dart';
import '../../domain/repositories/i_auth_repository.dart';

// ─── Role ─────────────────────────────────────────────────────────────────────

enum UserRole { user, publisher }

UserRole _parseRole(String? value) =>
    value == 'publisher' ? UserRole.publisher : UserRole.user;

/// Streams the current user's role from Firestore in real time.
/// Change `role` field in Firebase console → app updates immediately.
/// Defaults to [UserRole.user] when not logged in or field is absent.
final userRoleProvider = StreamProvider<UserRole>((ref) {
  final authStream = ref.watch(authStreamProvider);
  final uid = authStream.valueOrNull?.uid;

  if (uid == null) return Stream.value(UserRole.user);

  return sl<FirebaseFirestore>()
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((doc) => _parseRole(doc.data()?['role'] as String?));
});

final authStateProvider = StreamProvider<User?>((ref) {
  return sl<IAuthRepository>().authStateChanges();
});

final authStreamProvider = StreamProvider<User?>((ref) {
  return sl<IAuthRepository>().authStateChanges();
});

// ViewModel state
class AuthState {
  const AuthState({
    this.isLoading = false,
    this.error,
  });
  final bool isLoading;
  final String? error;

  AuthState copyWith({bool? isLoading, String? error}) => AuthState(
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class AuthViewModel extends Notifier<AuthState> {
  IAuthRepository get _repo => sl<IAuthRepository>();

  @override
  AuthState build() => const AuthState();

  Future<bool> register({
    required String email,
    required String password,
    required String username,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.register(email: email, password: password, username: username);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.login(email: email, password: password);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> logout() => _repo.logout();

  Future<void> sendPasswordResetEmail(String email) =>
      _repo.sendPasswordResetEmail(email);

  Future<String> getUsername() => _repo.getUsername();

  Future<bool> isUsernameTaken(String username) =>
      _repo.isUsernameTaken(username);

  Future<bool> reauthenticateAndDelete(String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.reauthenticateAndDelete(password);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  void clearError() => state = state.copyWith(error: null);
}

final authViewModelProvider = NotifierProvider<AuthViewModel, AuthState>(
  AuthViewModel.new,
);
