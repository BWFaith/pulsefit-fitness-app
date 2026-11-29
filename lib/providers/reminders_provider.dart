import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core_providers.dart';

class ReminderState {
  const ReminderState({
    this.enabled = true,
    this.time = const TimeOfDay(hour: 7, minute: 30),
    this.weekdays = const {1, 2, 3, 4, 5}, // DateTime.monday..sunday
  });

  final bool enabled;
  final TimeOfDay time;
  final Set<int> weekdays;

  ReminderState copyWith({bool? enabled, TimeOfDay? time, Set<int>? weekdays}) =>
      ReminderState(
        enabled: enabled ?? this.enabled,
        time: time ?? this.time,
        weekdays: weekdays ?? this.weekdays,
      );
}

class ReminderNotifier extends Notifier<ReminderState> {
  static const _kEnabled = 'pulsefit.reminder.enabled';
  static const _kHour = 'pulsefit.reminder.hour';
  static const _kMinute = 'pulsefit.reminder.minute';
  static const _kDays = 'pulsefit.reminder.days';

  @override
  ReminderState build() {
    final prefs = ref.read(sharedPrefsProvider);
    final days = prefs.getStringList(_kDays);
    return ReminderState(
      enabled: prefs.getBool(_kEnabled) ?? true,
      time: TimeOfDay(
        hour: prefs.getInt(_kHour) ?? 7,
        minute: prefs.getInt(_kMinute) ?? 30,
      ),
      weekdays: days == null
          ? const {1, 2, 3, 4, 5}
          : days.map(int.parse).toSet(),
    );
  }

  Future<void> _persistAndSchedule() async {
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setBool(_kEnabled, state.enabled);
    await prefs.setInt(_kHour, state.time.hour);
    await prefs.setInt(_kMinute, state.time.minute);
    await prefs.setStringList(_kDays, state.weekdays.map((d) => '$d').toList());

    final service = ref.read(notificationServiceProvider);
    if (state.enabled && state.weekdays.isNotEmpty) {
      await service.scheduleDaily(time: state.time, weekdays: state.weekdays);
    } else {
      await service.cancelAll();
    }
  }

  Future<bool> setEnabled(bool value) async {
    if (value) {
      final granted = await ref.read(notificationServiceProvider).requestPermission();
      if (!granted) return false;
    }
    state = state.copyWith(enabled: value);
    await _persistAndSchedule();
    return true;
  }

  Future<void> setTime(TimeOfDay t) async {
    state = state.copyWith(time: t);
    await _persistAndSchedule();
  }

  Future<void> toggleDay(int weekday) async {
    final next = {...state.weekdays};
    if (!next.add(weekday)) next.remove(weekday);
    state = state.copyWith(weekdays: next);
    await _persistAndSchedule();
  }
}

final reminderProvider =
    NotifierProvider<ReminderNotifier, ReminderState>(ReminderNotifier.new);
