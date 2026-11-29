import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/exercise_media.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../core/widgets/stat_tile.dart';
import '../../data/mock/exercise_data.dart';
import '../../providers/plans_provider.dart';
import '../plans/plan_widgets.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  const ExerciseDetailScreen({super.key, required this.exerciseId});
  final String exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(exerciseByIdProvider(exerciseId));
    final theme = Theme.of(context);
    final p = context.palette;

    if (e == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Exercise not found.')));
    }
    final related = ExerciseData.all
        .where((x) => x.muscle == e.muscle && x.id != e.id)
        .take(6)
        .toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ---- 1. Media -------------------------------------------------
          SliverBox(
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: IconButton.filledTonal(
                      tooltip: 'Back',
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                  ),
                  ExerciseMedia(
                    exercise: e,
                    height: 260,
                    radius: 28,
                    heroTag: 'exercise_${e.id}',
                  ),
                ],
              ),
            ),
          ),

          // ---- 2. Title + chips -----------------------------------------
          SliverBox(
            top: 20,
            child: ScrollReveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.name, style: theme.textTheme.displaySmall),
                  const SizedBox(height: 8),
                  Text(e.summary,
                      style:
                          theme.textTheme.bodyLarge?.copyWith(color: p.muted)),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      MetaChip(
                          icon: e.muscle.icon,
                          label: e.muscle.label,
                          onDark: false),
                      MetaChip(
                          icon: Icons.signal_cellular_alt_rounded,
                          label: e.level.label,
                          onDark: false),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ---- 3. Quick stats -------------------------------------------
          SliverBox(
            top: 20,
            child: ScrollReveal(
              child: Row(
                children: [
                  Expanded(
                    child: StatTile(
                      icon: Icons.local_fire_department_rounded,
                      label: 'Burn per min',
                      value: e.kcalPerMinute.toStringAsFixed(0),
                      unit: 'kcal',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatTile(
                      icon: Icons.fitness_center_rounded,
                      color: AppColors.violet,
                      label: 'Equipment',
                      value: e.equipment.split(',').first.split(' ').first,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ---- 4. Instructions ------------------------------------------
          const SliverBox(child: SectionHeader(title: 'How to do it')),
          SliverResponsive(
            sliver: SliverList.separated(
              itemCount: e.instructions.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) => ScrollReveal(
                offset: const Offset(-24, 0),
                child: AppCard(
                  padding: const EdgeInsets.all(16),
                  radius: 20,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                            gradient: AppColors.brandGradient,
                            shape: BoxShape.circle),
                        child: Text('${i + 1}',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(color: AppColors.onPrimary)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Text(e.instructions[i],
                              style: theme.textTheme.bodyMedium)),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ---- 5. Pro tips ----------------------------------------------
          const SliverBox(child: SectionHeader(title: 'Pro tips')),
          SliverBox(
            child: ScrollReveal(
              child: AppCard(
                color: AppColors.success.withValues(alpha: 0.10),
                borderColor: AppColors.success.withValues(alpha: 0.4),
                child: Column(
                  children: [
                    for (final t in e.tips)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.tips_and_updates_rounded,
                                size: 20, color: AppColors.success),
                            const SizedBox(width: 10),
                            Expanded(
                                child:
                                    Text(t, style: theme.textTheme.bodyMedium)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // ---- 6. Muscles worked ----------------------------------------
          const SliverBox(child: SectionHeader(title: 'Muscles worked')),
          SliverBox(
            child: ScrollReveal(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  MetaChip(
                      icon: Icons.bolt_rounded,
                      label: '${e.muscle.label} (primary)',
                      onDark: false),
                  for (final m in e.secondaryMuscles)
                    MetaChip(
                        icon: Icons.bolt_outlined, label: m, onDark: false),
                ],
              ),
            ),
          ),

          // ---- 7. Related -----------------------------------------------
          if (related.isNotEmpty) ...[
            const SliverBox(child: SectionHeader(title: 'Similar exercises')),
            SliverBox(
              bottom: 40,
              child: Column(
                children: [
                  for (var i = 0; i < related.length; i++)
                    StaggeredReveal(
                      index: i,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppCard(
                          padding: const EdgeInsets.all(14),
                          radius: 20,
                          onTap: () => context
                              .pushReplacement(Routes.exercise(related[i].id)),
                          child: Row(
                            children: [
                              Icon(related[i].muscle.icon, color: p.accentText),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(related[i].name,
                                        style: theme.textTheme.titleSmall),
                                    Text(related[i].equipment,
                                        style: theme.textTheme.bodySmall),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ] else
            const SliverGap(40),
        ],
      ),
    );
  }
}
