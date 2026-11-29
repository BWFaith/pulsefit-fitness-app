import 'package:flutter/material.dart';

/// Contract for scheduling the daily workout reminder.
/// The mock does nothing but succeed - see README for flutter_local_notifications.
abstract class NotificationService {
  Future<bool> requestPermission();
  Future<void> scheduleDaily({required TimeOfDay time, required Set<int> weekdays});
  Future<void> cancelAll();
}

class MockNotificationService implements NotificationService {
  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleDaily({required TimeOfDay time, required Set<int> weekdays}) async {
    // TODO(prod): zonedSchedule with flutter_local_notifications.
  }

  @override
  Future<void> cancelAll() async {}
}
