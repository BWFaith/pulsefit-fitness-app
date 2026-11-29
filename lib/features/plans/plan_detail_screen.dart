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
import '../../data/models/workout_plan.dart';
import '../../providers/auth_provider.dart';
import '../../providers/plans_provider.dart';
import 'plan_widgets.dart';

class PlanDetailScreen extends ConsumerWidget {
  const PlanDetailScreen({super.key, required this.planId});
  final String planId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(planByIdProvider(planId));
    final user = ref.watch(authProvider).user;
    final theme = Theme.of(context);
    final p = context.palette;

    if (plan == null) {
      return Scaffold(
        appBar: AppBar(),
        body:
            const Center(child: Text('This programme is no longer available.')),
      );
    }

    final locked = plan.isPremium && !(user?.isPremium ?? false);
    final equipment = <String>{
      for (final d in plan.days)
        for (final s in d.steps) s.exercise.equipment,
    }.toList()
      ..sort();
    final muscles = <String>{
      for (final d in plan.days)
        for (final s in d.steps) s.exercise.muscle.label,
    }.toList();

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ---- 1. Parallax header -------------------------------------
              SliverAppBar(
                pinned: true,
                expandedHeight: 280,
                backgroundColor: p.bg,
                leading: Padding(
                  padding: const EdgeInsets.all(6),
                  child: IconButton.filled(
                    tooltip: 'Back',
                    style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.35)),
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  titlePadding:
                      const EdgeInsetsDirectional.only(start: 64, bottom: 14),
                  title: Text(plan.title,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(color: Colors.white)),
                  background: DecoratedBox(
                    decoration: BoxDecoration(gradient: gradientFor(plan)),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -30,
                          top: 60,
                          child: Icon(plan.goal.icon,
                              size: 220,
                              color: Colors.white.withValues(alpha: 0.16)),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 64,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              MetaChip(
                                  icon: Icons.signal_cellular_alt_rounded,
                                  label: plan.level.label),
                              MetaChip(
                                  icon: plan.goal.icon, label: plan.goal.label),
                              if (plan.isPremium)
                                const MetaChip(
                                    icon: Icons.workspace_premium_rounded,
                                    label: 'Premium'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ---- 2. Overview stats --------------------------------------
              SliverBox(
                top: 20,
                child: ScrollReveal(
                  child: AppCard(
                    child: Row(
                      children: [
                        _Stat(Icons.calendar_month_rounded, '${plan.weeks}',
                            'weeks'),
                        _Stat(Icons.repeat_rounded, '${plan.daysPerWeek}',
                            'days / week'),
                        _Stat(Icons.timer_outlined, '${plan.minutesPerSession}',
                            'min'),
                        _Stat(Icons.local_fire_department_rounded,
                            '${plan.caloriesPerSession}', 'kcal'),
                      ],
                    ),
                  ),
                ),
              ),

              // ---- 3. About -----------------------------------------------
              const SliverBox(child: SectionHeader(title: 'About this plan')),
              SliverBox(
                child: ScrollReveal(
                  child: Text(
                    '${plan.subtitle}. Follow ${plan.daysPerWeek} sessions each week for ${plan.weeks} weeks. '
                    'Each session lists every exercise with sets, reps and rest so you can simply press start and follow along.',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),

              // ---- 4. Schedule --------------------------------------------
              const SliverBox(
                child: SectionHeader(
                    title: 'Weekly schedule',
                    subtitle: 'Tap a day to see exercises'),
              ),
              SliverResponsive(
                sliver: SliverList.separated(
                  itemCount: plan.days.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => StaggeredReveal(
                    index: i,
                    child: _DayCard(
                      plan: plan,
                      day: plan.days[i],
                      number: i + 1,
                      locked: locked,
                    ),
                  ),
                ),
              ),

              // ---- 5. Muscles + equipment ---------------------------------
              const SliverBox(child: SectionHeader(title: 'Muscles worked')),
              SliverBox(
                child: ScrollReveal(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final m in muscles)
                        MetaChip(
                            icon: Icons.bolt_rounded, label: m, onDark: false),
                    ],
                  ),
                ),
              ),
              const SliverBox(
                  child: SectionHeader(title: 'What you will need')),
              SliverBox(
                bottom: 140,
                child: ScrollReveal(
                  child: AppCard(
                    child: Column(
                      children: [
                        for (final e in equipment)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded,
                                    size: 20, color: AppColors.success),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Text(e,
                                        style: theme.textTheme.bodyMedium)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ---- Sticky CTA ---------------------------------------------------
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [p.bg.withValues(alpha: 0), p.bg, p.bg],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: locked
                          ? GradientButton(
                              label: 'Unlock with Premium',
                              icon: Icons.lock_open_rounded,
                              gradient: AppColors.violetGradient,
                              foreground: Colors.white,
                              onPressed: () =>
                                  context.push(Routes.subscription),
                            )
                          : GradientButton(
                              label: 'Start day 1',
                              icon: Icons.play_arrow_rounded,
                              onPressed: plan.days.isEmpty
                                  ? null
                                  : () => context.push(Routes.workout(
                                      plan.id, plan.days.first.id)),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.value, this.label);
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: context.palette.accentText, size: 22),
          const SizedBox(height: 6),
          FittedBox(child: Text(value, style: theme.textTheme.headlineSmall)),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _DayCard extends StatefulWidget {
  const _DayCard({
    required this.plan,
    required this.day,
    required this.number,
    required this.locked,
  });

  final WorkoutPlan plan;
  final WorkoutDay day;
  final int number;
  final bool locked;

  @override
  State<_DayCard> createState() => _DayCardState();
}

class _DayCardState extends State<_DayCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;
    final day = widget.day;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: gradientFor(widget.plan),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text('${widget.number}',
                        style: theme.textTheme.titleLarge
                            ?.copyWith(color: Colors.white)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(day.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium),
                        Text(
                            '${day.focus} - ${day.estimatedMinutes} min - ${day.steps.length} exercises',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: const Icon(Icons.expand_more_rounded),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      children: [
                        Divider(color: p.border),
                        for (final s in day.steps)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            minTileHeight: 52,
                            leading: Icon(s.exercise.muscle.icon,
                                color: p.accentText),
                            title: Text(s.exercise.name,
                                style: theme.textTheme.titleSmall),
                            subtitle: Text(
                                '${s.prescription} - rest ${s.restSeconds}s',
                                style: theme.textTheme.bodySmall),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () =>
                                context.push(Routes.exercise(s.exercise.id)),
                          ),
                        const SizedBox(height: 8),
                        GradientButton(
                          label:
                              widget.locked ? 'Premium only' : 'Start this day',
                          icon: widget.locked
                              ? Icons.lock_rounded
                              : Icons.play_arrow_rounded,
                          onPressed: widget.locked
                              ? () => context.push(Routes.subscription)
                              : () => context
                                  .push(Routes.workout(widget.plan.id, day.id)),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
