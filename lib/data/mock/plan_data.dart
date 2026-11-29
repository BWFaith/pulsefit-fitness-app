import '../models/enums.dart';
import '../models/workout_plan.dart';
import 'exercise_data.dart';

/// Seed workout plans. In production these come from your backend (see README).
class PlanData {
  PlanData._();

  static WorkoutStep _s(String id,
          {int sets = 3, int reps = 12, int seconds = 0, int rest = 45}) =>
      WorkoutStep(
        exercise: ExerciseData.byId(id),
        sets: sets,
        reps: reps,
        durationSeconds: seconds,
        restSeconds: rest,
      );

  static List<WorkoutPlan> seed() => [
        WorkoutPlan(
          id: 'starter_burn',
          title: 'Starter Burn',
          subtitle: 'Low-impact fat burn to build the habit',
          level: ExperienceLevel.beginner,
          goal: FitnessGoal.loseWeight,
          weeks: 4,
          gradientIndex: 0,
          days: [
            WorkoutDay(
              id: 'starter_burn_1',
              title: 'Day 1 - Full body kickstart',
              focus: 'Full body',
              steps: [
                _s('jumping_jacks', sets: 3, seconds: 30, rest: 30),
                _s('bodyweight_squat', reps: 12),
                _s('incline_push_up', reps: 10),
                _s('lunge', reps: 10),
                _s('plank', sets: 3, seconds: 20, rest: 30),
              ],
            ),
            WorkoutDay(
              id: 'starter_burn_2',
              title: 'Day 2 - Cardio core',
              focus: 'Cardio and core',
              steps: [
                _s('high_knees', sets: 3, seconds: 30, rest: 30),
                _s('bicycle_crunch', reps: 16),
                _s('superman', sets: 3, seconds: 20, rest: 30),
                _s('mountain_climber', sets: 3, seconds: 20, rest: 40),
              ],
            ),
            WorkoutDay(
              id: 'starter_burn_3',
              title: 'Day 3 - Lower body',
              focus: 'Legs and glutes',
              steps: [
                _s('bodyweight_squat', sets: 4, reps: 15),
                _s('lunge', sets: 3, reps: 12),
                _s('jumping_jacks', sets: 3, seconds: 40, rest: 30),
              ],
            ),
          ],
        ),
        WorkoutPlan(
          id: 'foundation_strength',
          title: 'Foundation Strength',
          subtitle: 'Learn the big movements the right way',
          level: ExperienceLevel.beginner,
          goal: FitnessGoal.buildMuscle,
          weeks: 6,
          gradientIndex: 2,
          days: [
            WorkoutDay(
              id: 'foundation_1',
              title: 'Day 1 - Push',
              focus: 'Chest, shoulders, triceps',
              steps: [
                _s('push_up', reps: 8),
                _s('lateral_raise', reps: 12),
                _s('tricep_dip', reps: 10),
                _s('plank', seconds: 30, rest: 30),
              ],
            ),
            WorkoutDay(
              id: 'foundation_2',
              title: 'Day 2 - Pull and legs',
              focus: 'Back, biceps, legs',
              steps: [
                _s('superman', seconds: 25, rest: 30),
                _s('bicep_curl', reps: 12),
                _s('bodyweight_squat', reps: 15),
                _s('lunge', reps: 10),
              ],
            ),
          ],
        ),
        WorkoutPlan(
          id: 'lean_machine',
          title: 'Lean Machine',
          subtitle: 'Strength circuits that torch calories',
          level: ExperienceLevel.intermediate,
          goal: FitnessGoal.loseWeight,
          weeks: 8,
          gradientIndex: 0,
          days: [
            WorkoutDay(
              id: 'lean_1',
              title: 'Day 1 - Metabolic upper',
              focus: 'Upper body circuit',
              steps: [
                _s('dumbbell_press', reps: 10, rest: 40),
                _s('bent_row', reps: 10, rest: 40),
                _s('shoulder_press', reps: 10, rest: 40),
                _s('mountain_climber', seconds: 30, rest: 30),
              ],
            ),
            WorkoutDay(
              id: 'lean_2',
              title: 'Day 2 - Metabolic lower',
              focus: 'Lower body circuit',
              steps: [
                _s('goblet_squat', reps: 12, rest: 40),
                _s('kettlebell_swing', reps: 15, rest: 40),
                _s('lunge', reps: 12, rest: 40),
                _s('bicycle_crunch', reps: 20, rest: 30),
              ],
            ),
            WorkoutDay(
              id: 'lean_3',
              title: 'Day 3 - Conditioning',
              focus: 'Cardio intervals',
              steps: [
                _s('burpee', reps: 10, rest: 40),
                _s('high_knees', seconds: 40, rest: 20),
                _s('kettlebell_swing', reps: 20, rest: 30),
              ],
            ),
            WorkoutDay(
              id: 'lean_4',
              title: 'Day 4 - Core and carry',
              focus: 'Core strength',
              steps: [
                _s('plank', seconds: 45, rest: 30),
                _s('bicycle_crunch', reps: 20, rest: 30),
                _s('superman', seconds: 30, rest: 30),
              ],
            ),
          ],
        ),
        WorkoutPlan(
          id: 'hypertrophy_split',
          title: 'Hypertrophy Split',
          subtitle: 'Classic 3-day split for muscle growth',
          level: ExperienceLevel.intermediate,
          goal: FitnessGoal.buildMuscle,
          weeks: 10,
          gradientIndex: 3,
          isPremium: true,
          days: [
            WorkoutDay(
              id: 'hyp_1',
              title: 'Push day',
              focus: 'Chest, shoulders, triceps',
              steps: [
                _s('dumbbell_press', sets: 4, reps: 8, rest: 75),
                _s('shoulder_press', sets: 3, reps: 10, rest: 60),
                _s('lateral_raise', sets: 3, reps: 15, rest: 45),
                _s('tricep_dip', sets: 3, reps: 12, rest: 45),
              ],
            ),
            WorkoutDay(
              id: 'hyp_2',
              title: 'Pull day',
              focus: 'Back and biceps',
              steps: [
                _s('bent_row', sets: 4, reps: 8, rest: 75),
                _s('deadlift', sets: 3, reps: 8, rest: 90),
                _s('bicep_curl', sets: 3, reps: 12, rest: 45),
              ],
            ),
            WorkoutDay(
              id: 'hyp_3',
              title: 'Leg day',
              focus: 'Quads, glutes, hamstrings',
              steps: [
                _s('goblet_squat', sets: 4, reps: 10, rest: 75),
                _s('lunge', sets: 3, reps: 12, rest: 60),
                _s('deadlift', sets: 3, reps: 10, rest: 90),
              ],
            ),
          ],
        ),
        WorkoutPlan(
          id: 'engine_builder',
          title: 'Engine Builder',
          subtitle: 'Boost stamina with intervals and tempo work',
          level: ExperienceLevel.intermediate,
          goal: FitnessGoal.endurance,
          weeks: 6,
          gradientIndex: 1,
          days: [
            WorkoutDay(
              id: 'engine_1',
              title: 'Interval session',
              focus: 'High-intensity intervals',
              steps: [
                _s('high_knees', sets: 5, seconds: 40, rest: 20),
                _s('jumping_jacks', sets: 4, seconds: 45, rest: 20),
                _s('mountain_climber', sets: 4, seconds: 40, rest: 20),
              ],
            ),
            WorkoutDay(
              id: 'engine_2',
              title: 'Tempo session',
              focus: 'Steady-state conditioning',
              steps: [
                _s('lunge', sets: 4, reps: 20, rest: 30),
                _s('bodyweight_squat', sets: 4, reps: 25, rest: 30),
                _s('burpee', sets: 3, reps: 10, rest: 45),
              ],
            ),
          ],
        ),
        WorkoutPlan(
          id: 'elite_shred',
          title: 'Elite Shred',
          subtitle: 'Advanced conditioning for serious athletes',
          level: ExperienceLevel.advanced,
          goal: FitnessGoal.loseWeight,
          weeks: 12,
          gradientIndex: 3,
          isPremium: true,
          days: [
            WorkoutDay(
              id: 'shred_1',
              title: 'Day 1 - Power circuit',
              focus: 'Explosive full body',
              steps: [
                _s('burpee', sets: 5, reps: 12, rest: 30),
                _s('kettlebell_swing', sets: 5, reps: 20, rest: 30),
                _s('mountain_climber', sets: 4, seconds: 45, rest: 20),
              ],
            ),
            WorkoutDay(
              id: 'shred_2',
              title: 'Day 2 - Heavy hinge',
              focus: 'Posterior chain',
              steps: [
                _s('deadlift', sets: 5, reps: 6, rest: 90),
                _s('bent_row', sets: 4, reps: 8, rest: 60),
                _s('plank', sets: 4, seconds: 60, rest: 30),
              ],
            ),
          ],
        ),
        WorkoutPlan(
          id: 'iron_athlete',
          title: 'Iron Athlete',
          subtitle: 'Advanced strength and size programme',
          level: ExperienceLevel.advanced,
          goal: FitnessGoal.buildMuscle,
          weeks: 12,
          gradientIndex: 1,
          isPremium: true,
          days: [
            WorkoutDay(
              id: 'iron_1',
              title: 'Upper power',
              focus: 'Chest, back, shoulders',
              steps: [
                _s('dumbbell_press', sets: 5, reps: 5, rest: 120),
                _s('bent_row', sets: 5, reps: 5, rest: 120),
                _s('shoulder_press', sets: 4, reps: 8, rest: 75),
              ],
            ),
            WorkoutDay(
              id: 'iron_2',
              title: 'Lower power',
              focus: 'Legs and posterior chain',
              steps: [
                _s('goblet_squat', sets: 5, reps: 8, rest: 120),
                _s('deadlift', sets: 5, reps: 5, rest: 150),
                _s('lunge', sets: 3, reps: 12, rest: 60),
              ],
            ),
          ],
        ),
        WorkoutPlan(
          id: 'daily_mobility',
          title: 'Daily Fit 15',
          subtitle: 'Quick 15 minute routine to stay active',
          level: ExperienceLevel.beginner,
          goal: FitnessGoal.stayFit,
          weeks: 4,
          gradientIndex: 2,
          days: [
            WorkoutDay(
              id: 'fit15_1',
              title: 'Fit 15 - Move',
              focus: 'Whole body',
              steps: [
                _s('jumping_jacks', sets: 2, seconds: 30, rest: 20),
                _s('bodyweight_squat', sets: 2, reps: 12, rest: 30),
                _s('push_up', sets: 2, reps: 8, rest: 30),
                _s('plank', sets: 2, seconds: 25, rest: 30),
              ],
            ),
          ],
        ),
      ];
}
