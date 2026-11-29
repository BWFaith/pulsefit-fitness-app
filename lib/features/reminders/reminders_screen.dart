import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/choice_pill.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../providers/reminders_provider.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(reminderProvider);
    final notifier = ref.read(reminderProvider.notifier);
    final theme = Theme.of(context);
    final p = context.palette;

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
                        child: Text('Reminders',
                            style: theme.textTheme.headlineMedium)),
                  ],
                ),
              ),
            ),
          ),

          // ---- 2. Master switch --------------------------------------------
          SliverBox(
            top: 20,
            child: ScrollReveal(
              child: AppCard(
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.notifications_active_rounded,
                      color: AppColors.primary, size: 30),
                  title: Text('Daily workout reminder',
                      style: theme.textTheme.titleMedium),
                  subtitle: Text('A nudge to keep your streak alive',
                      style: theme.textTheme.bodySmall),
                  value: r.enabled,
                  onChanged: (v) async {
                    final ok = await notifier.setEnabled(v);
                    if (!context.mounted || ok) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              'Allow notifications in system settings to enable reminders.')),
                    );
                  },
                ),
              ),
            ),
          ),

          // ---- 3. Time -----------------------------------------------------
          const SliverBox(child: SectionHeader(title: 'Time')),
          SliverBox(
            child: ScrollReveal(
              child: AppCard(
                onTap: r.enabled
                    ? () async {
                        final t = await showTimePicker(
                            context: context, initialTime: r.time);
                        if (t != null) await notifier.setTime(t);
                      }
                    : null,
                child: Opacity(
                  opacity: r.enabled ? 1 : 0.5,
                  child: Row(
                    children: [
                      Icon(Icons.schedule_rounded, color: p.accentText),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(r.time.format(context),
                            style: theme.textTheme.headlineMedium),
                      ),
                      Text('Change',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(color: p.accentText)),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ---- 4. Days -----------------------------------------------------
          const SliverBox(child: SectionHeader(title: 'Repeat on')),
          SliverBox(
            child: ScrollReveal(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < 7; i++)
                    ChoicePill(
                      label: _days[i],
                      selected: r.weekdays.contains(i + 1),
                      onTap:
                          r.enabled ? () => notifier.toggleDay(i + 1) : () {},
                    ),
                ],
              ),
            ),
          ),

          // ---- 5. Preview --------------------------------------------------
          const SliverBox(child: SectionHeader(title: 'Preview')),
          SliverBox(
            child: ScrollReveal(
              child: AppCard(
                color: p.cardAlt,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: AppColors.brandGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.bolt_rounded,
                          color: AppColors.onPrimary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('PulseFit - now',
                              style: theme.textTheme.bodySmall),
                          Text("Time to move! Today's workout is ready.",
                              style: theme.textTheme.titleSmall),
                          Text(
                              'Keep your streak going - it takes under 30 minutes.',
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---- 6. Tips -----------------------------------------------------
          const SliverBox(child: SectionHeader(title: 'Make it stick')),
          SliverBox(
            bottom: 40,
            child: Column(
              children: [
                for (final t in const [
                  'Pick a time you can keep even on busy days.',
                  'Lay out your workout clothes the night before.',
                  'Pair it with a habit you already have, like morning coffee.',
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            size: 20, color: AppColors.success),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(t, style: theme.textTheme.bodyMedium)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
