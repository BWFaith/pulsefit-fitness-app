import 'enums.dart';
import 'exercise.dart';

/// One exercise inside a workout day.
class WorkoutStep {
  const WorkoutStep({
    required this.exercise,
    this.sets = 3,
    this.reps = 12,
    this.durationSeconds = 0,
    this.restSeconds = 45,
  });

  final Exercise exercise;
  final int sets;
  final int reps;

  /// If > 0 the set is timed (e.g. plank 40s) instead of rep based.
  final int durationSeconds;
  final int restSeconds;

  bool get isTimed => durationSeconds > 0;

  String get prescription =>
      isTimed ? '$sets x ${durationSeconds}s' : '$sets x $reps reps';
}

class WorkoutDay {
  const WorkoutDay({
    required this.id,
    required this.title,
    required this.focus,
    required this.steps,
  });

  final String id;
  final String title;
  final String focus;
  final List<WorkoutStep> steps;

  int get estimatedMinutes {
    var seconds = 0;
    for (final s in steps) {
      final work = s.isTimed ? s.durationSeconds : s.reps * 3;
      seconds += (work + s.restSeconds) * s.sets;
    }
    return (seconds / 60).ceil();
  }

  int get estimatedCalories {
    var kcal = 0.0;
    for (final s in steps) {
      final work = s.isTimed ? s.durationSeconds : s.reps * 3;
      kcal += s.exercise.kcalPerMinute * (work * s.sets / 60);
    }
    return kcal.round();
  }

  int get totalSets => steps.fold(0, (a, s) => a + s.sets);

  WorkoutDay copyWith({String? title, String? focus, List<WorkoutStep>? steps}) =>
      WorkoutDay(
        id: id,
        title: title ?? this.title,
        focus: focus ?? this.focus,
        steps: steps ?? this.steps,
      );
}

class WorkoutPlan {
  const WorkoutPlan({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.level,
    required this.goal,
    required this.weeks,
    required this.days,
    this.isPremium = false,
    this.gradientIndex = 0,
    this.published = true,
  });

  final String id;
  final String title;
  final String subtitle;
  final ExperienceLevel level;
  final FitnessGoal goal;
  final int weeks;
  final List<WorkoutDay> days;
  final bool isPremium;
  final int gradientIndex;
  final bool published;

  int get daysPerWeek => days.length;
  int get minutesPerSession => days.isEmpty
      ? 0
      : (days.map((d) => d.estimatedMinutes).reduce((a, b) => a + b) / days.length).round();
  int get caloriesPerSession => days.isEmpty
      ? 0
      : (days.map((d) => d.estimatedCalories).reduce((a, b) => a + b) / days.length).round();

  WorkoutPlan copyWith({
    String? title,
    String? subtitle,
    ExperienceLevel? level,
    FitnessGoal? goal,
    int? weeks,
    List<WorkoutDay>? days,
    bool? isPremium,
    int? gradientIndex,
    bool? published,
  }) =>
      WorkoutPlan(
        id: id,
        title: title ?? this.title,
        subtitle: subtitle ?? this.subtitle,
        level: level ?? this.level,
        goal: goal ?? this.goal,
        weeks: weeks ?? this.weeks,
        days: days ?? this.days,
        isPremium: isPremium ?? this.isPremium,
        gradientIndex: gradientIndex ?? this.gradientIndex,
        published: published ?? this.published,
      );
}
