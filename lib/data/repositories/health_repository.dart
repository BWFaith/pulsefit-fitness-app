import 'package:flutter/foundation.dart';

enum HealthMetric { steps, heartRate, activeEnergy, sleep, weight, workouts }

extension HealthMetricInfo on HealthMetric {
  String get label => switch (this) {
        HealthMetric.steps => 'Steps',
        HealthMetric.heartRate => 'Heart rate',
        HealthMetric.activeEnergy => 'Active energy',
        HealthMetric.sleep => 'Sleep',
        HealthMetric.weight => 'Body weight',
        HealthMetric.workouts => 'Workouts',
      };

  String get description => switch (this) {
        HealthMetric.steps => 'Daily step count',
        HealthMetric.heartRate => 'Resting and workout heart rate',
        HealthMetric.activeEnergy => 'Calories burned from activity',
        HealthMetric.sleep => 'Sleep duration',
        HealthMetric.weight => 'Weight entries (two-way sync)',
        HealthMetric.workouts => 'Write completed workouts',
      };
}

class HealthSnapshot {
  const HealthSnapshot({
    required this.steps,
    required this.avgHeartRate,
    required this.activeKcal,
    required this.sleepHours,
    required this.syncedAt,
  });

  final int steps;
  final int avgHeartRate;
  final int activeKcal;
  final double sleepHours;
  final DateTime syncedAt;
}

/// Contract for Apple Health / Google Health Connect. See README for wiring the
/// `health` package. The mock returns believable demo values.
abstract class HealthRepository {
  String get platformName;
  Future<bool> requestAccess(Set<HealthMetric> metrics);
  Future<HealthSnapshot> sync(Set<HealthMetric> metrics);
}

class MockHealthRepository implements HealthRepository {
  @override
  String get platformName => defaultTargetPlatform == TargetPlatform.iOS
      ? 'Apple Health'
      : 'Google Fit / Health Connect';

  @override
  Future<bool> requestAccess(Set<HealthMetric> metrics) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return true;
  }

  @override
  Future<HealthSnapshot> sync(Set<HealthMetric> metrics) async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    final seed = DateTime.now().day;
    return HealthSnapshot(
      steps: 6200 + seed * 137,
      avgHeartRate: 62 + seed % 9,
      activeKcal: 380 + seed * 6,
      sleepHours: 6.5 + (seed % 5) * 0.3,
      syncedAt: DateTime.now(),
    );
  }
}
