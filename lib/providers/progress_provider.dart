import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/formatters.dart';
import '../data/models/progress_models.dart';
import 'auth_provider.dart';

class ProgressState {
  const ProgressState({required this.weights, required this.logs});

  final List<WeightEntry> weights;
  final List<WorkoutLog> logs;

  Set<DateTime> get workoutDays => logs.map((l) => Fmt.dayOnly(l.date)).toSet();

  int get totalWorkouts => logs.length;
  int get totalMinutes => logs.fold(0, (a, l) => a + l.minutes);
  int get totalCalories => logs.fold(0, (a, l) => a + l.calories);

  /// Consecutive days with a workout, ending today (or yesterday).
  int get currentStreak {
    final days = workoutDays;
    var cursor = Fmt.dayOnly(DateTime.now());
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    final sorted = workoutDays.toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? prev;
    for (final d in sorted) {
      if (prev != null && d.difference(prev).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) best = run;
      prev = d;
    }
    return best;
  }

  int workoutsInLastDays(int days) {
    final from = Fmt.dayOnly(DateTime.now()).subtract(Duration(days: days - 1));
    return workoutDays.where((d) => !d.isBefore(from)).length;
  }

  bool get doneToday => workoutDays.contains(Fmt.dayOnly(DateTime.now()));

  /// Workouts per week for the last [weeks] weeks (oldest first).
  List<int> weeklyCounts(int weeks) {
    final today = Fmt.dayOnly(DateTime.now());
    final startOfThisWeek = today.subtract(Duration(days: today.weekday - 1));
    return [
      for (var w = weeks - 1; w >= 0; w--)
        () {
          final start = startOfThisWeek.subtract(Duration(days: 7 * w));
          final end = start.add(const Duration(days: 7));
          return workoutDays
              .where((d) => !d.isBefore(start) && d.isBefore(end))
              .length;
        }(),
    ];
  }

  double? get startWeight => weights.isEmpty ? null : weights.first.kg;
  double? get latestWeight => weights.isEmpty ? null : weights.last.kg;
  double? get weightChange => (startWeight == null || latestWeight == null)
      ? null
      : latestWeight! - startWeight!;

  List<Achievement> get achievements => [
        Achievement(
          title: 'First step',
          description: 'Complete your first workout',
          unlocked: totalWorkouts >= 1,
          progress: (totalWorkouts / 1).clamp(0, 1).toDouble(),
        ),
        Achievement(
          title: '7-day streak',
          description: 'Work out 7 days in a row',
          unlocked: bestStreak >= 7,
          progress: (bestStreak / 7).clamp(0, 1).toDouble(),
        ),
        Achievement(
          title: '10 workouts',
          description: 'Finish 10 sessions',
          unlocked: totalWorkouts >= 10,
          progress: (totalWorkouts / 10).clamp(0, 1).toDouble(),
        ),
        Achievement(
          title: 'Calorie crusher',
          description: 'Burn 5,000 kcal in total',
          unlocked: totalCalories >= 5000,
          progress: (totalCalories / 5000).clamp(0, 1).toDouble(),
        ),
        Achievement(
          title: 'Iron habit',
          description: 'Complete 30 workouts',
          unlocked: totalWorkouts >= 30,
          progress: (totalWorkouts / 30).clamp(0, 1).toDouble(),
        ),
      ];

  ProgressState copyWith(
          {List<WeightEntry>? weights, List<WorkoutLog>? logs}) =>
      ProgressState(weights: weights ?? this.weights, logs: logs ?? this.logs);
}

class ProgressNotifier extends Notifier<ProgressState> {
  @override
  ProgressState build() {
    // read (not watch): logging a weight updates the profile and must not reset history.
    final user = ref.read(authProvider).user;
    final base = user?.weightKg ?? 72;
    final today = Fmt.dayOnly(DateTime.now());

    // Demo history so charts look alive on first launch.
    final weights = <WeightEntry>[
      for (var i = 7; i >= 0; i--)
        WeightEntry(
          date: today.subtract(Duration(days: i * 7)),
          kg: double.parse(
              (base + i * 0.35 - (i.isEven ? 0.1 : 0)).toStringAsFixed(1)),
        ),
    ];
    const offsets = [1, 2, 4, 5, 6, 8, 9, 11, 12, 15, 16, 19, 20, 23];
    final logs = <WorkoutLog>[
      for (final o in offsets)
        WorkoutLog(
          date: today.subtract(Duration(days: o)),
          title: o.isEven ? 'Full body kickstart' : 'Cardio core',
          minutes: 28 + (o % 4) * 6,
          calories: 210 + (o % 5) * 35,
        ),
    ];
    return ProgressState(weights: weights, logs: logs);
  }

  void addWeight(double kg) {
    final today = Fmt.dayOnly(DateTime.now());
    final next = [
      ...state.weights.where((w) => Fmt.dayOnly(w.date) != today),
      WeightEntry(date: today, kg: kg)
    ]..sort((a, b) => a.date.compareTo(b.date));
    state = state.copyWith(weights: next);
    ref
        .read(authProvider.notifier)
        .updateProfile((u) => u.copyWith(weightKg: kg));
  }

  void logWorkout(WorkoutLog log) =>
      state = state.copyWith(logs: [...state.logs, log]);
}

final progressProvider =
    NotifierProvider<ProgressNotifier, ProgressState>(ProgressNotifier.new);
