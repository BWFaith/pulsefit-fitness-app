import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../core/widgets/stat_tile.dart';
import '../../data/mock/exercise_data.dart';
import '../../providers/plans_provider.dart';

/// Admin panel. Only reachable when `user.isAdmin` (router redirect enforces it).
/// IMPORTANT: also enforce admin rights on your backend - UI checks are not security.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(plansProvider);
    final theme = Theme.of(context);
    final p = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 520 ? 4 : 2;
    final premiumCount = plans.where((e) => e.isPremium).length;
    final published = plans.where((e) => e.published).length;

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
                        child: Text('Admin panel',
                            style: theme.textTheme.headlineMedium)),
                  ],
                ),
              ),
            ),
          ),

          // ---- 2. KPIs ------------------------------------------------------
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
                        icon: Icons.fitness_center_rounded,
                        label: 'Programmes',
                        value: '${plans.length}')),
                StaggeredReveal(
                    index: 1,
                    child: StatTile(
                        icon: Icons.public_rounded,
                        color: AppColors.success,
                        label: 'Published',
                        value: '$published')),
                StaggeredReveal(
                    index: 2,
                    child: StatTile(
                        icon: Icons.workspace_premium_rounded,
                        color: AppColors.violet,
                        label: 'Premium plans',
                        value: '$premiumCount')),
                StaggeredReveal(
                    index: 3,
                    child: StatTile(
                        icon: Icons.video_library_rounded,
                        color: AppColors.water,
                        label: 'Exercises',
                        value: '${ExerciseData.all.length}')),
              ]),
            ),
          ),

          // ---- 3. Actions ---------------------------------------------------
          SliverBox(
            top: 20,
            child: GradientButton(
              label: 'Create new workout plan',
              icon: Icons.add_rounded,
              onPressed: () => context.push(Routes.adminEdit('new')),
            ),
          ),

          // ---- 4. Workout management list ----------------------------------
          const SliverBox(
            child: SectionHeader(
                title: 'Workout plans', subtitle: 'Edit, publish or delete'),
          ),
          SliverResponsive(
            sliver: SliverList.separated(
              itemCount: plans.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final plan = plans[i];
                return StaggeredReveal(
                  index: i,
                  child: AppCard(
                    padding: const EdgeInsets.all(14),
                    radius: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(plan.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium),
                                  Text(
                                      '${plan.level.label} - ${plan.goal.label} - ${plan.days.length} days${plan.isPremium ? ' - Premium' : ''}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                            Switch(
                              value: plan.published,
                              onChanged: (_) => ref
                                  .read(plansProvider.notifier)
                                  .togglePublished(plan.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () =>
                                  context.push(Routes.adminEdit(plan.id)),
                              icon: const Icon(Icons.edit_rounded, size: 18),
                              label: const Text('Edit'),
                            ),
                            TextButton.icon(
                              onPressed: () async {
                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (c) => AlertDialog(
                                    title: Text('Delete "${plan.title}"?'),
                                    content: const Text(
                                        'This removes the plan for all users.'),
                                    actions: [
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(c, false),
                                          child: const Text('Cancel')),
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(c, true),
                                          child: const Text('Delete',
                                              style: TextStyle(
                                                  color: AppColors.danger))),
                                    ],
                                  ),
                                );
                                if (ok == true) {
                                  ref
                                      .read(plansProvider.notifier)
                                      .remove(plan.id);
                                }
                              },
                              icon: const Icon(Icons.delete_outline_rounded,
                                  size: 18, color: AppColors.danger),
                              label: const Text('Delete',
                                  style: TextStyle(color: AppColors.danger)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ---- 5. Backend note ---------------------------------------------
          SliverBox(
            top: 20,
            bottom: 40,
            child: ScrollReveal(
              child: AppCard(
                color: p.cardAlt,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.cloud_sync_rounded,
                        color: AppColors.amber),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Changes here are stored in memory for the MVP. Connect PlansNotifier to Firestore or your API so edits reach every user.',
                        style: theme.textTheme.bodySmall,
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
