import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/choice_pill.dart';
import '../../core/widgets/exercise_media.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../data/models/enums.dart';
import '../../data/models/exercise.dart';
import '../../providers/plans_provider.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = context.palette;
    final exercises = ref.watch(filteredExercisesProvider);
    final muscle = ref.watch(exerciseMuscleFilterProvider);
    final width = MediaQuery.sizeOf(context).width;
    final cols = Responsive.columns(
        width - Responsive.sidePadding(width) * 2, minTile: 168, max: 4);

    return Scaffold(
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          // ---- 1. Header + search ---------------------------------------
          SliverBox(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Back',
                          onPressed: () => context.pop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text('Exercise library',
                                style: theme.textTheme.headlineMedium)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (v) =>
                          ref.read(exerciseSearchProvider.notifier).state = v,
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(
                        hintText: 'Search by name or equipment',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---- 2. Muscle filters ----------------------------------------
          const SliverGap(16),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: Responsive.sidePadding(width)),
                children: [
                  ChoicePill(
                    label: 'All',
                    selected: muscle == null,
                    onTap: () =>
                        ref.read(exerciseMuscleFilterProvider.notifier).state = null,
                  ),
                  for (final m in MuscleGroup.values) ...[
                    const SizedBox(width: 10),
                    ChoicePill(
                      label: m.label,
                      icon: m.icon,
                      selected: muscle == m,
                      onTap: () =>
                          ref.read(exerciseMuscleFilterProvider.notifier).state = m,
                    ),
                  ],
                ],
              ),
            ),
          ),

          // ---- 3. Count -------------------------------------------------
          SliverBox(
            top: 18,
            bottom: 12,
            child: Text('${exercises.length} exercises',
                style: theme.textTheme.bodySmall),
          ),

          // ---- 4. Grid --------------------------------------------------
          SliverResponsive(
            maxWidth: 1000,
            sliver: exercises.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Column(
                        children: [
                          Icon(Icons.search_off_rounded, size: 48, color: p.muted),
                          const SizedBox(height: 10),
                          Text('No exercises match your search.',
                              style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  )
                : SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      mainAxisExtent: 214,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => StaggeredReveal(
                        index: i,
                        child: _ExerciseTile(exercise: exercises[i]),
                      ),
                      childCount: exercises.length,
                    ),
                  ),
          ),

          // ---- 5. Footer tip --------------------------------------------
          SliverBox(
            top: 28,
            bottom: 40,
            child: ScrollReveal(
              child: AppCard(
                child: Row(
                  children: [
                    const Icon(Icons.health_and_safety_rounded,
                        color: AppColors.success, size: 30),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                          'Form first, weight second. If something hurts (not burns), stop and check your technique.',
                          style: theme.textTheme.bodyMedium),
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

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(10),
      radius: 22,
      onTap: () => context.push(Routes.exercise(exercise.id)),
      semanticLabel: '${exercise.name}, ${exercise.muscle.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExerciseMedia(
            exercise: exercise,
            height: 108,
            radius: 14,
            heroTag: 'exercise_${exercise.id}',
          ),
          const SizedBox(height: 10),
          Text(exercise.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(exercise.equipment,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall),
          const Spacer(),
          Row(
            children: [
              Icon(exercise.muscle.icon, size: 15, color: context.palette.accentText),
              const SizedBox(width: 4),
              Expanded(
                child: Text(exercise.muscle.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall),
              ),
              Text(exercise.level.label.substring(0, 3).toUpperCase(),
                  style: theme.textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}
