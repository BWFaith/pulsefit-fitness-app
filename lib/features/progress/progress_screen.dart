import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../core/widgets/stat_tile.dart';
import '../../providers/progress_provider.dart';
import 'progress_charts.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  void _logWeight(BuildContext context, WidgetRef ref, double current) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (c) => _LogWeightSheet(
        initial: current,
        onSave: (kg) {
          ref.read(progressProvider.notifier).addWeight(kg);
          Navigator.pop(c);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final theme = Theme.of(context);
    final p = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 520 ? 4 : 2;
    final change = progress.weightChange;
    final recent = progress.logs.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ---- 1. Header ----------------------------------------------------
          SliverBox(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Expanded(
                        child: Text('Progress',
                            style: theme.textTheme.displaySmall)),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          _logWeight(context, ref, progress.latestWeight ?? 70),
                      icon: const Icon(Icons.monitor_weight_rounded),
                      label: const Text('Log weight'),
                      style: FilledButton.styleFrom(
                          minimumSize: const Size(48, 48)),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---- 2. Summary stats --------------------------------------------
          SliverResponsive(
            top: 20,
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 132,
              ),
              delegate: SliverChildListDelegate([
                StaggeredReveal(
                    index: 0,
                    child: StatTile(
                        icon: Icons.local_fire_department_rounded,
                        label: 'Current streak',
                        value: '${progress.currentStreak}',
                        unit: 'days')),
                StaggeredReveal(
                    index: 1,
                    child: StatTile(
                        icon: Icons.emoji_events_rounded,
                        color: AppColors.amber,
                        label: 'Best streak',
                        value: '${progress.bestStreak}',
                        unit: 'days')),
                StaggeredReveal(
                    index: 2,
                    child: StatTile(
                        icon: Icons.fitness_center_rounded,
                        color: AppColors.success,
                        label: 'Workouts done',
                        value: '${progress.totalWorkouts}')),
                StaggeredReveal(
                    index: 3,
                    child: StatTile(
                        icon: Icons.bolt_rounded,
                        color: AppColors.rose,
                        label: 'Calories burned',
                        value: Fmt.number(progress.totalCalories))),
              ]),
            ),
          ),

          // ---- 3. Weight chart ---------------------------------------------
          SliverBox(
            child: SectionHeader(
              title: 'Body weight',
              subtitle: change == null
                  ? null
                  : '${change <= 0 ? '' : '+'}${change.toStringAsFixed(1)} kg since ${Fmt.shortDate(progress.weights.first.date)}',
            ),
          ),
          SliverBox(
            child: ScrollReveal(
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(14, 20, 18, 14),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                            '${progress.latestWeight?.toStringAsFixed(1) ?? '--'}',
                            style: theme.textTheme.displaySmall),
                        const SizedBox(width: 6),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text('kg', style: theme.textTheme.bodyMedium),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    WeightLineChart(entries: progress.weights),
                  ],
                ),
              ),
            ),
          ),

          // ---- 4. Weekly workouts ------------------------------------------
          const SliverBox(
            child: SectionHeader(
                title: 'Workouts per week', subtitle: 'Last 8 weeks'),
          ),
          SliverBox(
            child: ScrollReveal(
              child: AppCard(
                  child: WeeklyBarChart(counts: progress.weeklyCounts(8))),
            ),
          ),

          // ---- 5. Activity calendar ----------------------------------------
          const SliverBox(
            child: SectionHeader(
                title: 'Consistency', subtitle: 'Orange days are workouts'),
          ),
          SliverBox(
            child: ScrollReveal(
              child:
                  AppCard(child: ActivityHeatmap(days: progress.workoutDays)),
            ),
          ),

          // ---- 6. Achievements ---------------------------------------------
          const SliverBox(child: SectionHeader(title: 'Achievements')),
          SliverResponsive(
            sliver: SliverList.separated(
              itemCount: progress.achievements.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final a = progress.achievements[i];
                return StaggeredReveal(
                  index: i,
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    radius: 20,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient:
                                a.unlocked ? AppColors.brandGradient : null,
                            color: a.unlocked ? null : p.cardAlt,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            a.unlocked
                                ? Icons.emoji_events_rounded
                                : Icons.lock_outline_rounded,
                            color: a.unlocked ? AppColors.onPrimary : p.muted,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.title, style: theme.textTheme.titleSmall),
                              Text(a.description,
                                  style: theme.textTheme.bodySmall),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: a.progress),
                                  duration: const Duration(milliseconds: 900),
                                  builder: (c, v, _) => LinearProgressIndicator(
                                    value: v,
                                    minHeight: 6,
                                    color: AppColors.primary,
                                    backgroundColor: p.cardAlt,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ---- 7. Recent workouts ------------------------------------------
          const SliverBox(child: SectionHeader(title: 'Recent workouts')),
          SliverResponsive(
            bottom: 40,
            sliver: SliverList.separated(
              itemCount: recent.take(6).length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final l = recent[i];
                return StaggeredReveal(
                  index: i,
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    radius: 20,
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_rounded,
                            color: AppColors.success),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall),
                              Text(
                                  '${Fmt.shortDate(l.date)} - ${l.minutes} min - ${l.calories} kcal',
                                  style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LogWeightSheet extends StatefulWidget {
  const _LogWeightSheet({required this.initial, required this.onSave});
  final double initial;
  final ValueChanged<double> onSave;

  @override
  State<_LogWeightSheet> createState() => _LogWeightSheetState();
}

class _LogWeightSheetState extends State<_LogWeightSheet> {
  late double _kg = widget.initial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          24, 4, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Log today's weight", style: theme.textTheme.headlineSmall),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                tooltip: 'Decrease by 0.1',
                onPressed: () =>
                    setState(() => _kg = (_kg - 0.1).clamp(30, 250).toDouble()),
                icon: const Icon(Icons.remove_rounded),
              ),
              const SizedBox(width: 20),
              Text('${_kg.toStringAsFixed(1)} kg',
                  style: theme.textTheme.displaySmall),
              const SizedBox(width: 20),
              IconButton.filledTonal(
                tooltip: 'Increase by 0.1',
                onPressed: () =>
                    setState(() => _kg = (_kg + 0.1).clamp(30, 250).toDouble()),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          Slider(
            value: _kg.clamp(30, 250).toDouble(),
            min: 30,
            max: 250,
            onChanged: (v) =>
                setState(() => _kg = double.parse(v.toStringAsFixed(1))),
          ),
          const SizedBox(height: 10),
          GradientButton(label: 'Save', onPressed: () => widget.onSave(_kg)),
        ],
      ),
    );
  }
}
