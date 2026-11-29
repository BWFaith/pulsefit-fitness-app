import 'enums.dart';

class MealEntry {
  const MealEntry({
    required this.id,
    required this.name,
    required this.type,
    required this.calories,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
  });

  final String id;
  final String name;
  final MealType type;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
}
