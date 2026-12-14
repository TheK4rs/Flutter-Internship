
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/profile_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(FirebaseAuth.instance);
});

final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, User?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<User?> {
  late AuthRepository _repository;
  late ProfileRepository _profileRepository;

  @override
  Future<User?> build() async {
    _repository = ref.watch(authRepositoryProvider);
    _profileRepository = ref.watch(profileRepositoryProvider);

    return _repository.currentUser;
  }

  Future<void> _authenticate(
    Future<User?> Function() action,
  ) async {
    state = const AsyncLoading();

    try {
      final user = await action();

      if (user != null) {
        await _profileRepository.saveProfile(user);
      }

      state = AsyncData(user);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> signIn(String email, String password) {
    return _authenticate(
      () => _repository.signIn(email, password),
    );
  }

  Future<void> signUp(String email, String password) {
    return _authenticate(
      () => _repository.signUp(email, password),
    );
  }

  Future<void> signInWithGoogle() {
    return _authenticate(
      () => _repository.signInWithGoogle(),
    );
  }

  Future<void> signOut() async {
    await _repository.signOut();
  }
}
