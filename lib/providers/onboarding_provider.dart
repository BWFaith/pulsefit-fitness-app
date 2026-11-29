import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/enums.dart';

class OnboardingState {
  const OnboardingState({
    this.step = 0,
    this.age = 28,
    this.weightKg = 72,
    this.heightCm = 172,
    this.goal = FitnessGoal.stayFit,
    this.level = ExperienceLevel.beginner,
  });

  static const int totalSteps = 5;

  final int step;
  final int age;
  final double weightKg;
  final double heightCm;
  final FitnessGoal goal;
  final ExperienceLevel level;

  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));

  OnboardingState copyWith({
    int? step,
    int? age,
    double? weightKg,
    double? heightCm,
    FitnessGoal? goal,
    ExperienceLevel? level,
  }) =>
      OnboardingState(
        step: step ?? this.step,
        age: age ?? this.age,
        weightKg: weightKg ?? this.weightKg,
        heightCm: heightCm ?? this.heightCm,
        goal: goal ?? this.goal,
        level: level ?? this.level,
      );
}

class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void setStep(int s) => state = state.copyWith(step: s);
  void setAge(int v) => state = state.copyWith(age: v);
  void setWeight(double v) => state = state.copyWith(weightKg: v);
  void setHeight(double v) => state = state.copyWith(heightCm: v);
  void setGoal(FitnessGoal g) => state = state.copyWith(goal: g);
  void setLevel(ExperienceLevel l) => state = state.copyWith(level: l);
}

final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingState>(OnboardingNotifier.new);
