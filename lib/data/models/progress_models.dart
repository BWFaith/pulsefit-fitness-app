class WeightEntry {
  const WeightEntry({required this.date, required this.kg});
  final DateTime date;
  final double kg;
}

class WorkoutLog {
  const WorkoutLog({
    required this.date,
    required this.title,
    required this.minutes,
    required this.calories,
  });

  final DateTime date;
  final String title;
  final int minutes;
  final int calories;
}

class Achievement {
  const Achievement({
    required this.title,
    required this.description,
    required this.unlocked,
    required this.progress,
  });

  final String title;
  final String description;
  final bool unlocked;
  final double progress; // 0..1
}
