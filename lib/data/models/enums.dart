import 'package:flutter/material.dart';

enum FitnessGoal {
  loseWeight('Lose weight', 'Burn fat with high-energy sessions', Icons.local_fire_department_rounded),
  buildMuscle('Build muscle', 'Gain strength and size', Icons.fitness_center_rounded),
  stayFit('Stay fit', 'Keep a healthy, active routine', Icons.favorite_rounded),
  endurance('Boost endurance', 'Run longer, recover faster', Icons.directions_run_rounded);

  const FitnessGoal(this.label, this.description, this.icon);
  final String label;
  final String description;
  final IconData icon;
}

enum ExperienceLevel {
  beginner('Beginner', 'New to training or returning after a break'),
  intermediate('Intermediate', 'Train regularly, comfortable with the basics'),
  advanced('Advanced', 'Years of training, ready for a challenge');

  const ExperienceLevel(this.label, this.description);
  final String label;
  final String description;
}

enum MuscleGroup {
  chest('Chest', Icons.accessibility_new_rounded),
  back('Back', Icons.airline_seat_flat_rounded),
  legs('Legs', Icons.directions_walk_rounded),
  shoulders('Shoulders', Icons.sports_gymnastics_rounded),
  arms('Arms', Icons.sports_martial_arts_rounded),
  core('Core', Icons.self_improvement_rounded),
  cardio('Cardio', Icons.monitor_heart_rounded),
  fullBody('Full body', Icons.bolt_rounded);

  const MuscleGroup(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum MealType {
  breakfast('Breakfast', Icons.free_breakfast_rounded),
  lunch('Lunch', Icons.lunch_dining_rounded),
  dinner('Dinner', Icons.dinner_dining_rounded),
  snack('Snack', Icons.cookie_rounded);

  const MealType(this.label, this.icon);
  final String label;
  final IconData icon;
}
