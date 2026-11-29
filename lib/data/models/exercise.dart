import 'enums.dart';

class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.muscle,
    required this.equipment,
    required this.level,
    required this.summary,
    required this.instructions,
    required this.tips,
    this.gifUrl,
    this.kcalPerMinute = 7,
    this.secondaryMuscles = const [],
  });

  final String id;
  final String name;
  final MuscleGroup muscle;
  final String equipment;
  final ExperienceLevel level;
  final String summary;
  final List<String> instructions;
  final List<String> tips;

  /// Network URL or asset path (e.g. `assets/gifs/push_up.gif`). Optional.
  final String? gifUrl;
  final double kcalPerMinute;
  final List<String> secondaryMuscles;
}
