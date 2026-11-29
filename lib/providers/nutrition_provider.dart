import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../data/models/enums.dart';
import '../data/models/nutrition_models.dart';
import 'auth_provider.dart';

class NutritionState {
  const NutritionState({
    required this.meals,
    this.waterMl = 0,
    this.waterGoalMl = AppConstants.defaultWaterGoalMl,
  });

  final List<MealEntry> meals;
  final double waterMl;
  final double waterGoalMl;

  int get calories => meals.fold(0, (a, m) => a + m.calories);
  int get protein => meals.fold(0, (a, m) => a + m.protein);
  int get carbs => meals.fold(0, (a, m) => a + m.carbs);
  int get fat => meals.fold(0, (a, m) => a + m.fat);
  double get waterProgress => (waterMl / waterGoalMl).clamp(0, 1).toDouble();

  List<MealEntry> byType(MealType t) => meals.where((m) => m.type == t).toList();

  NutritionState copyWith({List<MealEntry>? meals, double? waterMl, double? waterGoalMl}) =>
      NutritionState(
        meals: meals ?? this.meals,
        waterMl: waterMl ?? this.waterMl,
        waterGoalMl: waterGoalMl ?? this.waterGoalMl,
      );
}

class NutritionNotifier extends Notifier<NutritionState> {
  @override
  NutritionState build() => const NutritionState(
        waterMl: 750,
        meals: [
          MealEntry(
              id: 'm1',
              name: 'Oats with berries',
              type: MealType.breakfast,
              calories: 340,
              protein: 12,
              carbs: 58,
              fat: 7),
          MealEntry(
              id: 'm2',
              name: 'Greek yogurt',
              type: MealType.breakfast,
              calories: 130,
              protein: 15,
              carbs: 8,
              fat: 3),
        ],
      );

  void addMeal(MealEntry meal) => state = state.copyWith(meals: [...state.meals, meal]);

  void removeMeal(String id) =>
      state = state.copyWith(meals: state.meals.where((m) => m.id != id).toList());

  void addWater(double ml) => state =
      state.copyWith(waterMl: (state.waterMl + ml).clamp(0, 6000).toDouble());

  void undoWater(double ml) => state =
      state.copyWith(waterMl: (state.waterMl - ml).clamp(0, 6000).toDouble());

  void setWaterGoal(double ml) => state = state.copyWith(waterGoalMl: ml);
}

final nutritionProvider =
    NotifierProvider<NutritionNotifier, NutritionState>(NutritionNotifier.new);

/// Daily calorie goal derived from the user's profile.
final calorieGoalProvider = Provider<int>((ref) {
  final user = ref.watch(authProvider).user;
  return user?.calorieTarget ?? AppConstants.defaultCalorieGoal;
});
