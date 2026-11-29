import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../core/widgets/stat_tile.dart';
import '../../data/repositories/health_repository.dart';
import '../../providers/core_providers.dart';
import '../../providers/health_provider.dart';

class HealthSyncScreen extends ConsumerWidget {
  const HealthSyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final h = ref.watch(healthProvider);
    final platform = ref.watch(healthRepositoryProvider).platformName;
    final notifier = ref.read(healthProvider.notifier);
    final theme = Theme.of(context);
    final p = context.palette;
    final isIos = defaultTargetPlatform == TargetPlatform.iOS;
    final snap = h.snapshot;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ---- 1. Header ----------------------------------------------------
          SliverBox(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    IconButton.filledTonal(
                      tooltip: 'Back',
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text('Health sync',
                            style: theme.textTheme.headlineMedium)),
                  ],
                ),
              ),
            ),
          ),

          // ---- 2. Connection card ------------------------------------------
          SliverBox(
            top: 20,
            child: ScrollReveal(
              child: AppCard(
                gradient: h.connected
                    ? AppColors.greenGradient
                    : AppColors.coolGradient,
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                            isIos
                                ? Icons.favorite_rounded
                                : Icons.monitor_heart_rounded,
                            color: Colors.white,
                            size: 38),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(platform,
                                  style: theme.textTheme.titleLarge
                                      ?.copyWith(color: Colors.white)),
                              Text(h.connected ? 'Connected' : 'Not connected',
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(color: Colors.white70)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    GradientButton(
                      label: h.connected ? 'Sync now' : 'Connect $platform',
                      icon:
                          h.connected ? Icons.sync_rounded : Icons.link_rounded,
                      loading: h.syncing,
                      gradient: const LinearGradient(
                          colors: [Colors.white, Colors.white]),
                      onPressed: h.connected ? notifier.sync : notifier.connect,
                    ),
                    if (h.connected) ...[
                      const SizedBox(height: 6),
                      Center(
                        child: TextButton(
                          onPressed: notifier.disconnect,
                          child: const Text('Disconnect',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // ---- 3. Today's synced data --------------------------------------
          if (snap != null) ...[
            SliverBox(
              child: SectionHeader(
                title: 'Synced today',
                subtitle: 'Last sync ${Fmt.time(snap.syncedAt)}',
              ),
            ),
            SliverResponsive(
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 132,
                ),
                delegate: SliverChildListDelegate([
                  StatTile(
                      icon: Icons.directions_walk_rounded,
                      label: 'Steps',
                      value: Fmt.number(snap.steps)),
                  StatTile(
                      icon: Icons.favorite_rounded,
                      color: AppColors.rose,
                      label: 'Avg heart rate',
                      value: '${snap.avgHeartRate}',
                      unit: 'bpm'),
                  StatTile(
                      icon: Icons.local_fire_department_rounded,
                      color: AppColors.amber,
                      label: 'Active energy',
                      value: '${snap.activeKcal}',
                      unit: 'kcal'),
                  StatTile(
                      icon: Icons.bedtime_rounded,
                      color: AppColors.violet,
                      label: 'Sleep',
                      value: snap.sleepHours.toStringAsFixed(1),
                      unit: 'h'),
                ]),
              ),
            ),
          ],

          // ---- 4. Data types -----------------------------------------------
          const SliverBox(
            child: SectionHeader(
                title: 'What to sync',
                subtitle: 'Choose the data PulseFit can use'),
          ),
          SliverResponsive(
            sliver: SliverList.separated(
              itemCount: HealthMetric.values.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final m = HealthMetric.values[i];
                return StaggeredReveal(
                  index: i,
                  child: AppCard(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    radius: 20,
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(m.label, style: theme.textTheme.titleSmall),
                      subtitle:
                          Text(m.description, style: theme.textTheme.bodySmall),
                      value: h.metrics.contains(m),
                      onChanged: (_) => notifier.toggleMetric(m),
                    ),
                  ),
                );
              },
            ),
          ),

          // ---- 5. Privacy ----------------------------------------------------
          SliverBox(
            top: 24,
            bottom: 40,
            child: ScrollReveal(
              child: AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.privacy_tip_rounded, color: p.accentText),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Health data is only read with your permission and is never sold or shared. You can revoke access any time in your phone settings.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
