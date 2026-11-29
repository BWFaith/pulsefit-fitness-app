import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../models/user_profile.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Contract for authentication. Swap [MockAuthRepository] for a Firebase / Supabase
/// implementation without touching any UI or provider code.
abstract class AuthRepository {
  Future<UserProfile?> restore();
  Future<UserProfile> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<UserProfile> signIn({required String email, required String password});
  Future<UserProfile> signInWithGoogle();
  Future<void> signOut();
  Future<void> save(UserProfile profile);
}

/// Local, in-memory + SharedPreferences implementation used for the MVP demo.
/// Any valid email and a password of 6+ characters signs in.
/// Use `admin@pulsefit.app` to unlock the admin panel.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'pulsefit.user';

  @override
  Future<UserProfile?> restore() async {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      return UserProfile.decode(raw);
    } catch (_) {
      await _prefs.remove(_key);
      return null;
    }
  }

  @override
  Future<UserProfile> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final profile = UserProfile(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim().toLowerCase(),
      isAdmin: email.trim().toLowerCase() == AppConstants.adminEmail,
    );
    await save(profile);
    return profile;
  }

  @override
  Future<UserProfile> signIn({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (password.length < 6) {
      throw const AuthException('Incorrect email or password.');
    }
    final existing = await restore();
    final normalized = email.trim().toLowerCase();
    final profile = (existing != null && existing.email == normalized)
        ? existing
        : UserProfile(
            id: 'u_${normalized.hashCode}',
            name: normalized.split('@').first,
            email: normalized,
            isAdmin: normalized == AppConstants.adminEmail,
            onboardingDone: false,
          );
    await save(profile);
    return profile;
  }

  @override
  Future<UserProfile> signInWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    // TODO(prod): replace with google_sign_in + FirebaseAuth credential exchange.
    final existing = await restore();
    final profile = existing ??
        const UserProfile(
          id: 'google_demo',
          name: 'Alex Morgan',
          email: 'alex.morgan@gmail.com',
        );
    await save(profile);
    return profile;
  }

  @override
  Future<void> signOut() async {
    // Keep the saved profile so onboarding answers survive a re-login in the demo.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await _prefs.setBool('pulsefit.signedOut', true);
  }

  @override
  Future<void> save(UserProfile profile) async {
    await _prefs.setString(_key, profile.encode());
    await _prefs.setBool('pulsefit.signedOut', false);
  }

  bool get wasSignedOut => _prefs.getBool('pulsefit.signedOut') ?? false;
}
