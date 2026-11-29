import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/choice_pill.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../data/models/enums.dart';
import '../../providers/auth_provider.dart';
import '../../providers/plans_provider.dart';
import 'plan_widgets.dart';

class PlansScreen extends ConsumerWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(authProvider).user;
    final level = ref.watch(planLevelFilterProvider);
    final plans = ref.watch(filteredPlansProvider);
    final recs = ref.watch(recommendedPlansProvider);
    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 900 ? 3 : (width >= 640 ? 2 : 1);
    final premiumUser = user?.isPremium ?? false;
    final best = recs.isEmpty ? null : recs.first;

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
                        child: Text('Workouts',
                            style: theme.textTheme.displaySmall)),
                    IconButton.filledTonal(
                      tooltip: 'Exercise library',
                      onPressed: () => context.push(Routes.library),
                      icon: const Icon(Icons.video_library_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---- 2. Featured for your goal ----------------------------------
          if (best != null) ...[
            SliverBox(
              child: SectionHeader(
                title: 'Best for you',
                subtitle:
                    'Goal: ${user?.goal.label ?? 'Stay fit'} - ${user?.level.label ?? 'Beginner'}',
              ),
            ),
            SliverBox(
              child: ScrollReveal(
                child: PlanCard(
                  plan: best,
                  height: 230,
                  locked: best.isPremium && !premiumUser,
                  onTap: () => context.push(Routes.plan(best.id)),
                ),
              ),
            ),
          ],

          // ---- 3. Level filters -------------------------------------------
          const SliverBox(
            child: SectionHeader(title: 'All programmes'),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(
                    horizontal: Responsive.sidePadding(width)),
                children: [
                  ChoicePill(
                    label: 'All',
                    selected: level == null,
                    onTap: () =>
                        ref.read(planLevelFilterProvider.notifier).state = null,
                  ),
                  for (final l in ExperienceLevel.values) ...[
                    const SizedBox(width: 10),
                    ChoicePill(
                      label: l.label,
                      selected: level == l,
                      onTap: () =>
                          ref.read(planLevelFilterProvider.notifier).state = l,
                    ),
                  ],
                ],
              ),
            ),
          ),

          // ---- 4. Plan grid -----------------------------------------------
          SliverResponsive(
            top: 16,
            maxWidth: 1100,
            sliver: plans.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Text('No programmes for this level yet.',
                            style: theme.textTheme.bodyMedium),
                      ),
                    ),
                  )
                : SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      mainAxisExtent: 216,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => StaggeredReveal(
                        index: i,
                        child: PlanCard(
                          plan: plans[i],
                          locked: plans[i].isPremium && !premiumUser,
                          onTap: () => context.push(Routes.plan(plans[i].id)),
                        ),
                      ),
                      childCount: plans.length,
                    ),
                  ),
          ),

          // ---- 5. Library promo -------------------------------------------
          SliverBox(
            top: 28,
            child: ScrollReveal(
              child: AppCard(
                onTap: () => context.push(Routes.library),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.violet.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(Icons.play_circle_rounded,
                          color: AppColors.violet, size: 30),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Exercise library',
                              style: theme.textTheme.titleMedium),
                          Text('Browse every move with GIFs and form cues.',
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

          // ---- 6. AI coach promo ------------------------------------------
          SliverBox(
            top: 14,
            bottom: 40,
            child: ScrollReveal(
              child: AppCard(
                gradient: AppColors.violetGradient,
                onTap: () => context.push(Routes.coach),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome_rounded,
                        color: Colors.white, size: 34),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Want a custom plan?',
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(color: Colors.white)),
                          Text(
                              'Ask the AI coach to build one around your week.',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: Colors.white70)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded,
                        color: Colors.white),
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
