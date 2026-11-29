import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/enums.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/auth_repository.dart';
import 'core_providers.dart';

enum AuthStatus { unknown, signedOut, signedIn }

class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.loading = false,
    this.error,
  });

  final AuthStatus status;
  final UserProfile? user;
  final bool loading;
  final String? error;

  bool get isSignedIn => status == AuthStatus.signedIn && user != null;
  bool get needsOnboarding => isSignedIn && !(user!.onboardingDone);

  AuthState copyWith({
    AuthStatus? status,
    UserProfile? user,
    bool? loading,
    String? error,
    bool clearError = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: user ?? this.user,
        loading: loading ?? this.loading,
        error: clearError ? null : (error ?? this.error),
      );
}

class AuthNotifier extends Notifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    final prefs = ref.read(sharedPrefsProvider);
    final wasSignedOut = prefs.getBool('pulsefit.signedOut') ?? false;
    _restore(wasSignedOut);
    return const AuthState();
  }

  Future<void> _restore(bool wasSignedOut) async {
    final user = await _repo.restore();
    if (user != null && !wasSignedOut) {
      state = AuthState(status: AuthStatus.signedIn, user: user);
    } else {
      state = const AuthState(status: AuthStatus.signedOut);
    }
  }

  Future<bool> signIn(String email, String password) => _run(
        () => _repo.signIn(email: email, password: password),
      );

  Future<bool> signUp(String name, String email, String password) => _run(
        () => _repo.signUp(name: name, email: email, password: password),
      );

  Future<bool> signInWithGoogle() => _run(_repo.signInWithGoogle);

  Future<bool> _run(Future<UserProfile> Function() action) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final user = await action();
      state = AuthState(status: AuthStatus.signedIn, user: user);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(loading: false, error: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(loading: false, error: 'Something went wrong. Try again.');
      return false;
    }
  }

  void clearError() => state = state.copyWith(clearError: true);

  Future<void> signOut() async {
    await _repo.signOut();
    state = const AuthState(status: AuthStatus.signedOut);
  }

  Future<void> updateProfile(UserProfile Function(UserProfile) change) async {
    final user = state.user;
    if (user == null) return;
    final next = change(user);
    await _repo.save(next);
    state = state.copyWith(user: next);
  }

  Future<void> completeOnboarding({
    required int age,
    required double weightKg,
    required double heightCm,
    required FitnessGoal goal,
    required ExperienceLevel level,
  }) =>
      updateProfile((u) => u.copyWith(
            age: age,
            weightKg: weightKg,
            heightCm: heightCm,
            goal: goal,
            level: level,
            onboardingDone: true,
          ));

  Future<void> setPremium(bool value) =>
      updateProfile((u) => u.copyWith(isPremium: value));
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
