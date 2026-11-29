import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories/ai_coach_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/health_repository.dart';
import '../data/repositories/notification_service.dart';

/// Overridden in `main()` with the real instance.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider must be overridden'),
);

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => MockAuthRepository(ref.watch(sharedPrefsProvider)));

final aiCoachRepositoryProvider =
    Provider<AiCoachRepository>((ref) => MockAiCoachRepository());

final healthRepositoryProvider =
    Provider<HealthRepository>((ref) => MockHealthRepository());

final notificationServiceProvider =
    Provider<NotificationService>((ref) => MockNotificationService());
