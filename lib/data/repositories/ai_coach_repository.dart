import '../models/chat_message.dart';
import '../models/enums.dart';
import '../models/user_profile.dart';

/// Contract for the AI coach. The mock below generates plans locally so the MVP
/// works offline. Replace with a call to your backend / the Claude API (see README).
abstract class AiCoachRepository {
  Future<ChatMessage> reply(String prompt, UserProfile profile);
}

class MockAiCoachRepository implements AiCoachRepository {
  @override
  Future<ChatMessage> reply(String prompt, UserProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    final q = prompt.toLowerCase();
    final now = DateTime.now();
    final id = 'ai_${now.microsecondsSinceEpoch}';

    if (q.contains('meal') || q.contains('diet') || q.contains('eat') || q.contains('food')) {
      return ChatMessage(
        id: id,
        time: now,
        isUser: false,
        text:
            'Here is a one-day meal plan around ${profile.calorieTarget} kcal for your goal to ${profile.goal.label.toLowerCase()}.',
        card: PlanCardData(
          title: 'Your meal plan',
          items: _mealPlan(profile),
          footer: 'Adjust portions up or down by about 10% based on hunger and energy.',
        ),
      );
    }

    if (q.contains('workout') || q.contains('plan') || q.contains('train') || q.contains('routine')) {
      return ChatMessage(
        id: id,
        time: now,
        isUser: false,
        text:
            'Built for a ${profile.level.label.toLowerCase()} lifter focused on ${profile.goal.label.toLowerCase()}. Train 3 to 4 days a week and rest in between.',
        card: PlanCardData(
          title: '4-day workout plan',
          items: _workoutPlan(profile),
          footer: 'Add 1 rep per set each week until you hit the top of the range.',
        ),
      );
    }

    if (q.contains('sore') || q.contains('recover') || q.contains('rest')) {
      return ChatMessage(
        id: id,
        time: now,
        isUser: false,
        text:
            'Mild soreness is normal. Try 10 minutes of light walking, gentle stretching, 7 to 9 hours of sleep and enough protein. If pain is sharp or lasts more than 3 days, rest and consider checking with a professional.',
      );
    }

    return ChatMessage(
      id: id,
      time: now,
      isUser: false,
      text:
          'Great question, ${profile.firstName}. Ask me to build a workout plan, create a meal plan, or help with recovery and motivation. I can tailor everything to your goal to ${profile.goal.label.toLowerCase()}.',
    );
  }

  List<String> _workoutPlan(UserProfile p) {
    switch (p.goal) {
      case FitnessGoal.loseWeight:
        return const [
          'Mon - Full body circuit, 4 rounds',
          'Tue - 25 min intervals + core',
          'Thu - Lower body strength + carries',
          'Sat - Long steady cardio, 40 min',
        ];
      case FitnessGoal.buildMuscle:
        return const [
          'Mon - Push: press, shoulders, triceps',
          'Tue - Pull: rows, deadlift hinge, biceps',
          'Thu - Legs: squats, lunges, calves',
          'Sat - Upper body volume + core',
        ];
      case FitnessGoal.endurance:
        return const [
          'Mon - Easy run or cycle, 30 min',
          'Wed - Intervals 6 x 2 min hard',
          'Fri - Tempo effort, 20 min',
          'Sun - Long slow session, 50 min',
        ];
      case FitnessGoal.stayFit:
        return const [
          'Mon - Full body strength',
          'Wed - Cardio mix + mobility',
          'Fri - Full body strength',
          'Sun - Active recovery walk',
        ];
    }
  }

  List<String> _mealPlan(UserProfile p) {
    final k = p.calorieTarget;
    int part(double f) => (k * f / 10).round() * 10;
    return [
      'Breakfast (${part(.25)} kcal) - Greek yogurt, oats, berries',
      'Lunch (${part(.30)} kcal) - Chicken, rice, mixed vegetables',
      'Snack (${part(.15)} kcal) - Apple and a handful of almonds',
      'Dinner (${part(.30)} kcal) - Salmon, sweet potato, greens',
    ];
  }
}
