import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/progress_models.dart';
import '../data/models/workout_plan.dart';
import 'progress_provider.dart';

enum SessionPhase { ready, work, rest, finished }

class SessionState {
  const SessionState({
    this.day,
    this.stepIndex = 0,
    this.setIndex = 0,
    this.phase = SessionPhase.ready,
    this.secondsLeft = 0,
    this.phaseTotal = 1,
    this.paused = false,
    this.elapsed = 0,
    this.completedSets = 0,
    this.workSeconds = 0,
  });

  final WorkoutDay? day;
  final int stepIndex;
  final int setIndex;
  final SessionPhase phase;
  final int secondsLeft;
  final int phaseTotal;
  final bool paused;
  final int elapsed;
  final int completedSets;
  final int workSeconds; // count-up seconds inside a rep-based set

  WorkoutStep? get step =>
      (day == null || stepIndex >= day!.steps.length) ? null : day!.steps[stepIndex];

  int get totalSets => day?.totalSets ?? 0;
  double get overallProgress => totalSets == 0 ? 0 : completedSets / totalSets;
  int get calories => (elapsed / 60 * 7.5).round();

  /// The step that follows the current rest, for the "Up next" card.
  ({WorkoutStep step, int setNumber})? get upNext {
    final d = day;
    final s = step;
    if (d == null || s == null) return null;
    if (setIndex + 1 < s.sets) return (step: s, setNumber: setIndex + 2);
    if (stepIndex + 1 < d.steps.length) return (step: d.steps[stepIndex + 1], setNumber: 1);
    return null;
  }

  SessionState copyWith({
    WorkoutDay? day,
    int? stepIndex,
    int? setIndex,
    SessionPhase? phase,
    int? secondsLeft,
    int? phaseTotal,
    bool? paused,
    int? elapsed,
    int? completedSets,
    int? workSeconds,
  }) =>
      SessionState(
        day: day ?? this.day,
        stepIndex: stepIndex ?? this.stepIndex,
        setIndex: setIndex ?? this.setIndex,
        phase: phase ?? this.phase,
        secondsLeft: secondsLeft ?? this.secondsLeft,
        phaseTotal: phaseTotal ?? this.phaseTotal,
        paused: paused ?? this.paused,
        elapsed: elapsed ?? this.elapsed,
        completedSets: completedSets ?? this.completedSets,
        workSeconds: workSeconds ?? this.workSeconds,
      );
}

/// Drives the workout timer and rest timer.
class SessionNotifier extends Notifier<SessionState> {
  Timer? _timer;
  static const int getReadySeconds = 5;

  @override
  SessionState build() {
    ref.onDispose(() => _timer?.cancel());
    return const SessionState();
  }

  void start(WorkoutDay day) {
    _timer?.cancel();
    state = SessionState(
      day: day,
      phase: SessionPhase.ready,
      secondsLeft: getReadySeconds,
      phaseTotal: getReadySeconds,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (state.paused || state.phase == SessionPhase.finished || state.day == null) return;
    final elapsed = state.elapsed + 1;

    switch (state.phase) {
      case SessionPhase.ready:
        if (state.secondsLeft <= 1) {
          _beginWork(elapsed);
        } else {
          state = state.copyWith(secondsLeft: state.secondsLeft - 1, elapsed: elapsed);
        }
      case SessionPhase.work:
        final step = state.step;
        if (step == null) return;
        if (step.isTimed) {
          if (state.secondsLeft <= 1) {
            completeSet(elapsedOverride: elapsed);
          } else {
            state = state.copyWith(secondsLeft: state.secondsLeft - 1, elapsed: elapsed);
          }
        } else {
          state = state.copyWith(workSeconds: state.workSeconds + 1, elapsed: elapsed);
        }
      case SessionPhase.rest:
        if (state.secondsLeft <= 1) {
          _endRest(elapsed);
        } else {
          state = state.copyWith(secondsLeft: state.secondsLeft - 1, elapsed: elapsed);
        }
      case SessionPhase.finished:
        break;
    }
  }

  void _beginWork(int elapsed) {
    final step = state.step;
    if (step == null) return;
    state = state.copyWith(
      phase: SessionPhase.work,
      secondsLeft: step.isTimed ? step.durationSeconds : 0,
      phaseTotal: step.isTimed ? step.durationSeconds : 1,
      workSeconds: 0,
      elapsed: elapsed,
    );
  }

  /// Called by the timer (timed sets) or by the user tapping "Set done" (rep sets).
  void completeSet({int? elapsedOverride}) {
    final step = state.step;
    final day = state.day;
    if (step == null || day == null || state.phase != SessionPhase.work) return;
    final elapsed = elapsedOverride ?? state.elapsed;
    final done = state.completedSets + 1;
    final lastSet = state.setIndex + 1 >= step.sets;
    final lastStep = state.stepIndex + 1 >= day.steps.length;

    if (lastSet && lastStep) {
      _finish(done, elapsed);
      return;
    }
    state = state.copyWith(
      phase: SessionPhase.rest,
      secondsLeft: step.restSeconds,
      phaseTotal: step.restSeconds,
      completedSets: done,
      elapsed: elapsed,
    );
  }

  void _endRest(int elapsed) {
    final step = state.step;
    if (step == null) return;
    final lastSet = state.setIndex + 1 >= step.sets;
    state = state.copyWith(
      stepIndex: lastSet ? state.stepIndex + 1 : state.stepIndex,
      setIndex: lastSet ? 0 : state.setIndex + 1,
      elapsed: elapsed,
    );
    _beginWork(elapsed);
  }

  void skipRest() {
    if (state.phase == SessionPhase.rest) _endRest(state.elapsed);
  }

  void skipReady() {
    if (state.phase == SessionPhase.ready) _beginWork(state.elapsed);
  }

  void addRest(int seconds) {
    if (state.phase != SessionPhase.rest) return;
    state = state.copyWith(
      secondsLeft: state.secondsLeft + seconds,
      phaseTotal: state.phaseTotal + seconds,
    );
  }

  void togglePause() => state = state.copyWith(paused: !state.paused);

  /// Jump to the next / previous exercise.
  void skipExercise() {
    final day = state.day;
    if (day == null) return;
    if (state.stepIndex + 1 >= day.steps.length) {
      _finish(state.completedSets, state.elapsed);
      return;
    }
    state = state.copyWith(stepIndex: state.stepIndex + 1, setIndex: 0);
    _beginWork(state.elapsed);
  }

  void _finish(int completedSets, int elapsed) {
    _timer?.cancel();
    state = state.copyWith(
      phase: SessionPhase.finished,
      completedSets: completedSets,
      elapsed: elapsed,
      secondsLeft: 0,
    );
    final day = state.day!;
    ref.read(progressProvider.notifier).logWorkout(
          WorkoutLog(
            date: DateTime.now(),
            title: day.title,
            minutes: (elapsed / 60).ceil().clamp(1, 999).toInt(),
            calories: state.calories.clamp(day.estimatedCalories ~/ 2, 9999).toInt(),
          ),
        );
  }

  void quit() {
    _timer?.cancel();
    state = const SessionState();
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);
