import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock/exercise_data.dart';
import '../data/mock/plan_data.dart';
import '../data/models/enums.dart';
import '../data/models/exercise.dart';
import '../data/models/workout_plan.dart';
import 'auth_provider.dart';

/// Source of truth for workout plans. The admin panel mutates this notifier;
/// swap the seed for a Firestore/REST stream in production.
class PlansNotifier extends Notifier<List<WorkoutPlan>> {
  @override
  List<WorkoutPlan> build() => PlanData.seed();

  void upsert(WorkoutPlan plan) {
    final i = state.indexWhere((p) => p.id == plan.id);
    if (i == -1) {
      state = [plan, ...state];
    } else {
      final next = [...state];
      next[i] = plan;
      state = next;
    }
  }

  void remove(String id) => state = state.where((p) => p.id != id).toList();

  void togglePublished(String id) {
    state = [
      for (final p in state) p.id == id ? p.copyWith(published: !p.published) : p,
    ];
  }
}

final plansProvider = NotifierProvider<PlansNotifier, List<WorkoutPlan>>(PlansNotifier.new);

/// Only published plans (what regular users see).
final publishedPlansProvider = Provider<List<WorkoutPlan>>(
  (ref) => ref.watch(plansProvider).where((p) => p.published).toList(),
);

final planByIdProvider = Provider.family<WorkoutPlan?, String>((ref, id) {
  for (final p in ref.watch(plansProvider)) {
    if (p.id == id) return p;
  }
  return null;
});

/// Plans that match the user's goal and level, best matches first.
final recommendedPlansProvider = Provider<List<WorkoutPlan>>((ref) {
  final user = ref.watch(authProvider).user;
  final plans = ref.watch(publishedPlansProvider);
  if (user == null) return plans;
  int score(WorkoutPlan p) =>
      (p.goal == user.goal ? 2 : 0) + (p.level == user.level ? 2 : 0);
  final sorted = [...plans]..sort((a, b) => score(b).compareTo(score(a)));
  return sorted;
});

/// Today's workout = the next day in the best-matching plan.
final todaysWorkoutProvider = Provider<({WorkoutPlan plan, WorkoutDay day})?>((ref) {
  final recs = ref.watch(recommendedPlansProvider);
  if (recs.isEmpty) return null;
  final plan = recs.first;
  if (plan.days.isEmpty) return null;
  final day = plan.days[(DateTime.now().weekday - 1) % plan.days.length];
  return (plan: plan, day: day);
});

// ---- Filters -------------------------------------------------------------

final planLevelFilterProvider = StateProvider<ExperienceLevel?>((ref) => null);

final filteredPlansProvider = Provider<List<WorkoutPlan>>((ref) {
  final level = ref.watch(planLevelFilterProvider);
  final plans = ref.watch(publishedPlansProvider);
  return level == null ? plans : plans.where((p) => p.level == level).toList();
});

// ---- Exercise library ----------------------------------------------------

final exerciseSearchProvider = StateProvider<String>((ref) => '');
final exerciseMuscleFilterProvider = StateProvider<MuscleGroup?>((ref) => null);

final filteredExercisesProvider = Provider<List<Exercise>>((ref) {
  final q = ref.watch(exerciseSearchProvider).trim().toLowerCase();
  final muscle = ref.watch(exerciseMuscleFilterProvider);
  return ExerciseData.all.where((e) {
    final matchesMuscle = muscle == null || e.muscle == muscle;
    final matchesQuery = q.isEmpty ||
        e.name.toLowerCase().contains(q) ||
        e.equipment.toLowerCase().contains(q);
    return matchesMuscle && matchesQuery;
  }).toList();
});

final exerciseByIdProvider = Provider.family<Exercise?, String>((ref, id) {
  for (final e in ExerciseData.all) {
    if (e.id == id) return e;
  }
  return null;
});
