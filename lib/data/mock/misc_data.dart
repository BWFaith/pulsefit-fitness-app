import '../models/subscription_plan.dart';

class MiscData {
  MiscData._();

  static const List<SubscriptionPlan> subscriptionPlans = [
    SubscriptionPlan(
      id: 'monthly',
      title: 'Monthly',
      price: 9.99,
      period: 'month',
      perMonthLabel: '\$9.99 / month',
    ),
    SubscriptionPlan(
      id: 'yearly',
      title: 'Yearly',
      price: 59.99,
      period: 'year',
      perMonthLabel: 'Only \$5.00 / month',
      badge: 'Best value',
      saveLabel: 'Save 50%',
    ),
  ];

  static const List<String> premiumFeatures = [
    'Unlimited AI coach conversations',
    'Personalised meal and workout plans',
    'All advanced and premium programmes',
    'Apple Health and Google Fit sync',
    'Advanced progress analytics',
    'Ad-free, offline workouts',
  ];

  static const List<(String, String)> faqs = [
    ('Can I cancel anytime?',
        'Yes. Cancel in your App Store or Google Play subscription settings. You keep access until the period ends.'),
    ('Is there a free trial?',
        'New subscribers get a 7-day free trial on the yearly plan.'),
    ('What happens to my data if I cancel?',
        'Your history stays safe. You simply lose access to premium features.'),
    ('Can I switch plans?',
        'Yes, you can upgrade from monthly to yearly at any time.'),
  ];

  static const List<String> dailyTips = [
    'Sleep is when muscles rebuild. Aim for 7 to 9 hours tonight.',
    'Drink a glass of water before every meal to stay hydrated and full.',
    'Progress beats perfection. A short workout still counts.',
    'Warm up for five minutes to protect your joints.',
    'Protein at every meal helps recovery and keeps hunger in check.',
    'Track one thing today: workouts, water or weight. Small data compounds.',
    'Rest days are part of the plan, not a break from it.',
  ];
}
