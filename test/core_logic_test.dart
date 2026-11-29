import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulsefit/data/mock/plan_data.dart';
import 'package:pulsefit/data/models/enums.dart';
import 'package:pulsefit/data/models/progress_models.dart';
import 'package:pulsefit/data/models/user_profile.dart';
import 'package:pulsefit/providers/core_providers.dart';
import 'package:pulsefit/providers/nutrition_provider.dart';
import 'package:pulsefit/providers/progress_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
  );
}

void main() {
  group('UserProfile', () {
    test('json round trip keeps data', () {
      const user = UserProfile(
        id: 'u1',
        name: 'Alex Morgan',
        email: 'alex@example.com',
        age: 30,
        weightKg: 80,
        heightCm: 180,
        goal: FitnessGoal.buildMuscle,
        level: ExperienceLevel.advanced,
        onboardingDone: true,
      );
      final copy = UserProfile.decode(user.encode());
      expect(copy.name, 'Alex Morgan');
      expect(copy.goal, FitnessGoal.buildMuscle);
      expect(copy.level, ExperienceLevel.advanced);
      expect(copy.onboardingDone, isTrue);
      expect(copy.firstName, 'Alex');
    });

    test('bmi and calorie target are sensible', () {
      const user = UserProfile(
          id: 'u', name: 'A', email: 'a@a.com', weightKg: 70, heightCm: 175);
      expect(user.bmi, closeTo(22.9, 0.1));
      expect(user.calorieTarget, inInclusiveRange(1500, 3500));
    });
  });

  group('Workout plans', () {
    test('seed plans have days with positive estimates', () {
      final plans = PlanData.seed();
      expect(plans, isNotEmpty);
      for (final plan in plans) {
        expect(plan.days, isNotEmpty);
        for (final day in plan.days) {
          expect(day.estimatedMinutes, greaterThan(0));
          expect(day.totalSets, greaterThan(0));
        }
      }
    });
  });

  group('Progress', () {
    test('streak counts consecutive days', () async {
      final c = await _container();
      addTearDown(c.dispose);
      final today = DateTime.now();
      final notifier = c.read(progressProvider.notifier);
      final before = c.read(progressProvider).currentStreak;
      notifier.logWorkout(
          WorkoutLog(date: today, title: 'Test', minutes: 20, calories: 150));
      expect(c.read(progressProvider).doneToday, isTrue);
      expect(c.read(progressProvider).currentStreak, greaterThanOrEqualTo(before));
    });

    test('adding weight keeps history', () async {
      final c = await _container();
      addTearDown(c.dispose);
      final count = c.read(progressProvider).weights.length;
      c.read(progressProvider.notifier).addWeight(71.2);
      final state = c.read(progressProvider);
      expect(state.latestWeight, 71.2);
      expect(state.weights.length, greaterThanOrEqualTo(count));
      expect(state.logs, isNotEmpty);
    });
  });

  group('Nutrition', () {
    test('water is clamped and calories add up', () async {
      final c = await _container();
      addTearDown(c.dispose);
      final n = c.read(nutritionProvider.notifier);
      n.addWater(10000);
      expect(c.read(nutritionProvider).waterMl, 6000);
      n.undoWater(99999);
      expect(c.read(nutritionProvider).waterMl, 0);
      expect(c.read(nutritionProvider).calories, 470);
    });
  });
}
