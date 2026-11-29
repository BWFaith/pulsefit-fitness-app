import 'dart:convert';

import 'enums.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.age = 25,
    this.weightKg = 70,
    this.heightCm = 170,
    this.goal = FitnessGoal.stayFit,
    this.level = ExperienceLevel.beginner,
    this.isPremium = false,
    this.isAdmin = false,
    this.onboardingDone = false,
  });

  final String id;
  final String name;
  final String email;
  final int age;
  final double weightKg;
  final double heightCm;
  final FitnessGoal goal;
  final ExperienceLevel level;
  final bool isPremium;
  final bool isAdmin;
  final bool onboardingDone;

  String get firstName => name.trim().isEmpty ? 'Athlete' : name.trim().split(' ').first;

  double get bmi {
    final m = heightCm / 100;
    return m <= 0 ? 0 : weightKg / (m * m);
  }

  String get bmiLabel {
    final b = bmi;
    if (b < 18.5) return 'Underweight';
    if (b < 25) return 'Healthy range';
    if (b < 30) return 'Overweight';
    return 'Obese range';
  }

  /// Rough daily calorie target (Mifflin-St Jeor, neutral gender, light activity).
  int get calorieTarget {
    final bmr = 10 * weightKg + 6.25 * heightCm - 5 * age - 78;
    var tdee = bmr * 1.45;
    switch (goal) {
      case FitnessGoal.loseWeight:
        tdee -= 400;
      case FitnessGoal.buildMuscle:
        tdee += 300;
      case FitnessGoal.stayFit:
      case FitnessGoal.endurance:
        break;
    }
    return (tdee / 50).round() * 50;
  }

  UserProfile copyWith({
    String? name,
    String? email,
    int? age,
    double? weightKg,
    double? heightCm,
    FitnessGoal? goal,
    ExperienceLevel? level,
    bool? isPremium,
    bool? isAdmin,
    bool? onboardingDone,
  }) =>
      UserProfile(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        age: age ?? this.age,
        weightKg: weightKg ?? this.weightKg,
        heightCm: heightCm ?? this.heightCm,
        goal: goal ?? this.goal,
        level: level ?? this.level,
        isPremium: isPremium ?? this.isPremium,
        isAdmin: isAdmin ?? this.isAdmin,
        onboardingDone: onboardingDone ?? this.onboardingDone,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'age': age,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'goal': goal.name,
        'level': level.name,
        'isPremium': isPremium,
        'isAdmin': isAdmin,
        'onboardingDone': onboardingDone,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        age: j['age'] as int? ?? 25,
        weightKg: (j['weightKg'] as num?)?.toDouble() ?? 70,
        heightCm: (j['heightCm'] as num?)?.toDouble() ?? 170,
        goal: FitnessGoal.values.firstWhere(
          (g) => g.name == j['goal'],
          orElse: () => FitnessGoal.stayFit,
        ),
        level: ExperienceLevel.values.firstWhere(
          (l) => l.name == j['level'],
          orElse: () => ExperienceLevel.beginner,
        ),
        isPremium: j['isPremium'] as bool? ?? false,
        isAdmin: j['isAdmin'] as bool? ?? false,
        onboardingDone: j['onboardingDone'] as bool? ?? false,
      );

  String encode() => jsonEncode(toJson());
  static UserProfile decode(String s) =>
      UserProfile.fromJson(jsonDecode(s) as Map<String, dynamic>);
}
