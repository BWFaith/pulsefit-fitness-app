import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/health_repository.dart';
import 'core_providers.dart';

class HealthState {
  const HealthState({
    this.connected = false,
    this.syncing = false,
    this.metrics = const {HealthMetric.steps, HealthMetric.activeEnergy, HealthMetric.workouts},
    this.snapshot,
  });

  final bool connected;
  final bool syncing;
  final Set<HealthMetric> metrics;
  final HealthSnapshot? snapshot;

  HealthState copyWith({
    bool? connected,
    bool? syncing,
    Set<HealthMetric>? metrics,
    HealthSnapshot? snapshot,
  }) =>
      HealthState(
        connected: connected ?? this.connected,
        syncing: syncing ?? this.syncing,
        metrics: metrics ?? this.metrics,
        snapshot: snapshot ?? this.snapshot,
      );
}

class HealthNotifier extends Notifier<HealthState> {
  @override
  HealthState build() => const HealthState();

  Future<bool> connect() async {
    state = state.copyWith(syncing: true);
    final ok = await ref.read(healthRepositoryProvider).requestAccess(state.metrics);
    state = state.copyWith(connected: ok, syncing: false);
    if (ok) await sync();
    return ok;
  }

  Future<void> sync() async {
    if (!state.connected) return;
    state = state.copyWith(syncing: true);
    final snap = await ref.read(healthRepositoryProvider).sync(state.metrics);
    state = state.copyWith(snapshot: snap, syncing: false);
  }

  void toggleMetric(HealthMetric m) {
    final next = {...state.metrics};
    if (!next.add(m)) next.remove(m);
    state = state.copyWith(metrics: next);
  }

  void disconnect() => state = const HealthState();
}

final healthProvider = NotifierProvider<HealthNotifier, HealthState>(HealthNotifier.new);
