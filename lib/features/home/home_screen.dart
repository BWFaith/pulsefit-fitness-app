import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/scroll_fade_header.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../core/widgets/stat_tile.dart';
import '../../data/mock/misc_data.dart';
import '../../providers/auth_provider.dart';
import '../../providers/nutrition_provider.dart';
import '../../providers/plans_provider.dart';
import '../../providers/progress_provider.dart';
import '../plans/plan_widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final progress = ref.watch(progressProvider);
    final nutrition = ref.watch(nutritionProvider);
    final calorieGoal = ref.watch(calorieGoalProvider);
    final today = ref.watch(todaysWorkoutProvider);
    final recommended = ref.watch(recommendedPlansProvider);
    final theme = Theme.of(context);
    final p = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final statCols = width >= 520 ? 4 : 2;
    final tip = MiscData.dailyTips[DateTime.now().weekday - 1];

    return Scaffold(
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          // ---- 1. Greeting hero (parallax) ----------------------------------
          SliverBox(
            child: ScrollFadeHeader(
              controller: _scroll,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(Fmt.longDate(DateTime.now()),
                                style: theme.textTheme.bodySmall),
                            const SizedBox(height: 2),
                            Text('${Fmt.greeting()},',
                                style: theme.textTheme.bodyLarge
                                    ?.copyWith(color: p.muted)),
                            Text(user?.firstName ?? 'Athlete',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.displaySmall),
                          ],
                        ),
                      ),
                      _StreakBadge(days: progress.currentStreak),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ---- 2. Today's workout -----------------------------------------
          SliverBox(
            top: 20,
            child: ScrollReveal(
              child: today == null
                  ? const SizedBox.shrink()
                  : _TodayCard(
                      planTitle: today.plan.title,
                      dayTitle: today.day.title,
                      minutes: today.day.estimatedMinutes,
                      kcal: today.day.estimatedCalories,
                      exercises: today.day.steps.length,
                      done: progress.doneToday,
                      gradient: gradientFor(today.plan),
                      onStart: () => context
                          .push(Routes.workout(today.plan.id, today.day.id)),
                      onDetails: () => context.push(Routes.plan(today.plan.id)),
                    ),
            ),
          ),

          // ---- 3. Weekly streak -------------------------------------------
          const SliverBox(
              child: SectionHeader(
                  title: 'This week', subtitle: 'Every day counts')),
          SliverBox(
            child: ScrollReveal(child: _WeekStrip(days: progress.workoutDays)),
          ),

          // ---- 4. Stats grid ----------------------------------------------
          const SliverBox(child: SectionHeader(title: 'Today at a glance')),
          SliverResponsive(
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: statCols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 132,
              ),
              delegate: SliverChildListDelegate([
                StaggeredReveal(
                  index: 0,
                  child: StatTile(
                    icon: Icons.local_fire_department_rounded,
                    label: 'Calories eaten',
                    value: Fmt.number(nutrition.calories),
                    unit: '/ ${Fmt.number(calorieGoal)}',
                  ),
                ),
                StaggeredReveal(
                  index: 1,
                  child: StatTile(
                    icon: Icons.water_drop_rounded,
                    color: AppColors.water,
                    label: 'Water',
                    value: (nutrition.waterMl / 1000).toStringAsFixed(2),
                    unit: 'L',
                  ),
                ),
                StaggeredReveal(
                  index: 2,
                  child: StatTile(
                    icon: Icons.fitness_center_rounded,
                    color: AppColors.success,
                    label: 'Workouts (7 days)',
                    value: '${progress.workoutsInLastDays(7)}',
                  ),
                ),
                StaggeredReveal(
                  index: 3,
                  child: StatTile(
                    icon: Icons.timer_rounded,
                    color: AppColors.violet,
                    label: 'Total minutes',
                    value: Fmt.number(progress.totalMinutes),
                  ),
                ),
              ]),
            ),
          ),

          // ---- 5. Quick actions -------------------------------------------
          const SliverBox(child: SectionHeader(title: 'Quick actions')),
          SliverBox(
            child: ScrollReveal(
              child: LayoutBuilder(builder: (context, c) {
                final actions = [
                  (
                    Icons.auto_awesome_rounded,
                    'AI coach',
                    AppColors.rose,
                    Routes.coach
                  ),
                  (
                    Icons.video_library_rounded,
                    'Exercises',
                    AppColors.violet,
                    Routes.library
                  ),
                  (
                    Icons.watch_rounded,
                    'Health sync',
                    AppColors.success,
                    Routes.health
                  ),
                  (
                    Icons.alarm_rounded,
                    'Reminders',
                    AppColors.amber,
                    Routes.reminders
                  ),
                ];
                final w = (c.maxWidth - 36) / 4;
                return Row(
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      SizedBox(
                        width: w,
                        child: _QuickAction(
                          icon: actions[i].$1,
                          label: actions[i].$2,
                          color: actions[i].$3,
                          onTap: () => context.push(actions[i].$4),
                        ),
                      ),
                    ],
                  ],
                );
              }),
            ),
          ),

          // ---- 6. Recommended plans carousel ------------------------------
          SliverBox(
            child: SectionHeader(
              title: 'Picked for you',
              subtitle: 'Matched to your goal and level',
              actionLabel: 'See all',
              onAction: () => context.go(Routes.plans),
            ),
          ),
          SliverToBoxAdapter(
            child: ScrollReveal(
              child: SizedBox(
                height: 232,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                      horizontal: Responsive.sidePadding(width)),
                  scrollDirection: Axis.horizontal,
                  itemCount: recommended.take(5).length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, i) {
                    final plan = recommended[i];
                    return SizedBox(
                      width: width < 400 ? width * 0.78 : 300,
                      child: PlanCard(
                        plan: plan,
                        locked: plan.isPremium && !(user?.isPremium ?? false),
                        onTap: () => context.push(Routes.plan(plan.id)),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // ---- 7. Daily tip -----------------------------------------------
          SliverBox(
            top: 24,
            child: ScrollReveal(
              child: AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_rounded,
                        color: AppColors.amber, size: 30),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Tip of the day',
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(tip, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---- 8. Water quick-add + upgrade -------------------------------
          SliverBox(
            top: 16,
            child: ScrollReveal(
              child: AppCard(
                child: Row(
                  children: [
                    ProgressRing(
                      value: nutrition.waterProgress,
                      size: 76,
                      stroke: 9,
                      gradient: AppColors.coolGradient,
                      child: Text('${(nutrition.waterProgress * 100).round()}%',
                          style: theme.textTheme.titleMedium),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Stay hydrated',
                              style: theme.textTheme.titleMedium),
                          Text(
                              '${Fmt.number(nutrition.waterMl)} of ${Fmt.number(nutrition.waterGoalMl)} ml',
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          ref.read(nutritionProvider.notifier).addWater(250),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('250 ml'),
                      style: FilledButton.styleFrom(
                          minimumSize: const Size(48, 48)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (!(user?.isPremium ?? false))
            SliverBox(
              top: 16,
              bottom: 40,
              child: ScrollReveal(
                child: AppCard(
                  gradient: AppColors.violetGradient,
                  onTap: () => context.push(Routes.subscription),
                  child: Row(
                    children: [
                      const Icon(Icons.workspace_premium_rounded,
                          color: Colors.white, size: 36),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Go Premium',
                                style: theme.textTheme.titleLarge
                                    ?.copyWith(color: Colors.white)),
                            Text('AI coach, advanced plans and health sync.',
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
            )
          else
            const SliverGap(40),
        ],
      ),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.days});
  final int days;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$days day streak',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_fire_department_rounded,
                color: AppColors.onPrimary, size: 22),
            const SizedBox(width: 4),
            Text('$days',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(color: AppColors.onPrimary)),
          ],
        ),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.planTitle,
    required this.dayTitle,
    required this.minutes,
    required this.kcal,
    required this.exercises,
    required this.done,
    required this.gradient,
    required this.onStart,
    required this.onDetails,
  });

  final String planTitle;
  final String dayTitle;
  final int minutes;
  final int kcal;
  final int exercises;
  final bool done;
  final Gradient gradient;
  final VoidCallback onStart;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      gradient: gradient,
      padding: const EdgeInsets.all(22),
      radius: 30,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(done ? 'COMPLETED TODAY' : "TODAY'S WORKOUT",
                    style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.white, fontSize: 12, letterSpacing: 1)),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Plan details',
                onPressed: onDetails,
                icon:
                    const Icon(Icons.open_in_new_rounded, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(dayTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineMedium
                  ?.copyWith(color: Colors.white)),
          const SizedBox(height: 2),
          Text(planTitle,
              style:
                  theme.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              MetaChip(icon: Icons.timer_outlined, label: '$minutes min'),
              MetaChip(
                  icon: Icons.local_fire_department_rounded,
                  label: '~$kcal kcal'),
              MetaChip(
                  icon: Icons.format_list_numbered_rounded,
                  label: '$exercises exercises'),
            ],
          ),
          const SizedBox(height: 20),
          GradientButton(
            label: done ? 'Train again' : 'Start workout',
            icon: Icons.play_arrow_rounded,
            gradient:
                const LinearGradient(colors: [Colors.white, Colors.white]),
            foreground: AppColors.onPrimary,
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.days});
  final Set<DateTime> days;

  @override
  Widget build(BuildContext context) {
    final today = Fmt.dayOnly(DateTime.now());
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final theme = Theme.of(context);
    final p = context.palette;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Builder(builder: (context) {
                final d = monday.add(Duration(days: i));
                final done = days.contains(d);
                final isToday = d == today;
                return Semantics(
                  label:
                      '${Fmt.weekday(d)}: ${done ? 'workout done' : 'no workout'}',
                  child: Column(
                    children: [
                      Text(Fmt.weekday(d).substring(0, 1),
                          style: theme.textTheme.bodySmall),
                      const SizedBox(height: 8),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: done ? AppColors.brandGradient : null,
                          color: done ? null : p.cardAlt,
                          shape: BoxShape.circle,
                          border: isToday
                              ? Border.all(color: AppColors.primary, width: 2)
                              : null,
                        ),
                        child: done
                            ? const Icon(Icons.check_rounded,
                                size: 20, color: AppColors.onPrimary)
                            : Text('${d.day}',
                                style: theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      radius: 20,
      semanticLabel: label,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
