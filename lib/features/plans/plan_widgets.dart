import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../data/models/workout_plan.dart';

LinearGradient gradientFor(WorkoutPlan plan) =>
    AppColors.planGradients[plan.gradientIndex % AppColors.planGradients.length];

class MetaChip extends StatelessWidget {
  const MetaChip({super.key, required this.icon, required this.label, this.onDark = true});

  final IconData icon;
  final String label;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final fg = onDark ? Colors.white : context.palette.text;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: onDark ? Colors.white.withValues(alpha: 0.2) : context.palette.cardAlt,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Flexible(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: fg, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

/// Gradient programme card used on Home (carousel) and Workouts (list).
class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.plan,
    required this.onTap,
    this.locked = false,
    this.height,
  });

  final WorkoutPlan plan;
  final VoidCallback onTap;
  final bool locked;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: height,
      child: AppCard(
        onTap: onTap,
        gradient: gradientFor(plan),
        padding: const EdgeInsets.all(18),
        semanticLabel:
            '${plan.title}, ${plan.level.label}, ${plan.weeks} weeks${locked ? ', premium' : ''}',
        child: Stack(
          children: [
            Positioned(
              right: -14,
              bottom: -14,
              child: Icon(plan.goal.icon,
                  size: 96, color: Colors.white.withValues(alpha: 0.16)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    MetaChip(icon: Icons.signal_cellular_alt_rounded, label: plan.level.label),
                    const Spacer(),
                    if (plan.isPremium)
                      Icon(locked ? Icons.lock_rounded : Icons.workspace_premium_rounded,
                          color: Colors.white, size: 20),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(plan.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: Colors.white.withValues(alpha: 0.9))),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        MetaChip(icon: Icons.calendar_month_rounded, label: '${plan.weeks} wks'),
                        MetaChip(
                            icon: Icons.timer_outlined,
                            label: '${plan.minutesPerSession} min'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
