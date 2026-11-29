import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../core/widgets/stat_tile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/reminders_provider.dart';
import '../../providers/theme_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final progress = ref.watch(progressProvider);
    final mode = ref.watch(themeModeProvider);
    final reminder = ref.watch(reminderProvider);
    final theme = Theme.of(context);
    final p = context.palette;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ---- 1. Identity card --------------------------------------------
          SliverBox(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: ScrollReveal(
                  child: AppCard(
                    gradient: user.isPremium ? AppColors.violetGradient : null,
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: AppColors.primary,
                          child: Text(
                            user.firstName.substring(0, 1).toUpperCase(),
                            style: theme.textTheme.headlineMedium
                                ?.copyWith(color: AppColors.onPrimary),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.name.isEmpty ? 'Athlete' : user.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                          color: user.isPremium
                                              ? Colors.white
                                              : null)),
                              Text(user.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                      color: user.isPremium
                                          ? Colors.white70
                                          : null)),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                      user.isPremium
                                          ? Icons.workspace_premium_rounded
                                          : Icons.person_outline_rounded,
                                      size: 16,
                                      color: user.isPremium
                                          ? Colors.white
                                          : p.muted),
                                  const SizedBox(width: 4),
                                  Text(user.isPremium ? 'Premium' : 'Free plan',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                              color: user.isPremium
                                                  ? Colors.white
                                                  : null)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ---- 2. Body stats -----------------------------------------------
          const SliverBox(child: SectionHeader(title: 'Your numbers')),
          SliverBox(
            child: ScrollReveal(
              child: Row(
                children: [
                  Expanded(
                      child: StatTile(
                          icon: Icons.monitor_weight_rounded,
                          label: 'Weight',
                          value: user.weightKg.toStringAsFixed(1),
                          unit: 'kg')),
                  const SizedBox(width: 12),
                  Expanded(
                      child: StatTile(
                          icon: Icons.height_rounded,
                          color: AppColors.violet,
                          label: 'Height',
                          value: user.heightCm.round().toString(),
                          unit: 'cm')),
                  const SizedBox(width: 12),
                  Expanded(
                      child: StatTile(
                          icon: Icons.favorite_rounded,
                          color: AppColors.success,
                          label: user.bmiLabel,
                          value: user.bmi.toStringAsFixed(1),
                          unit: 'BMI')),
                ],
              ),
            ),
          ),
          SliverBox(
            top: 12,
            child: ScrollReveal(
              child: AppCard(
                child: Row(
                  children: [
                    Icon(user.goal.icon, color: p.accentText),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                          'Goal: ${user.goal.label} - ${user.level.label} - ${progress.totalWorkouts} workouts done',
                          style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---- 3. Appearance -----------------------------------------------
          const SliverBox(
            child: SectionHeader(
                title: 'Appearance',
                subtitle: 'System follows your phone setting'),
          ),
          SliverBox(
            child: ScrollReveal(
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                style:
                    SegmentedButton.styleFrom(minimumSize: const Size(48, 52)),
                segments: const [
                  ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto_rounded),
                      label: Text('System')),
                  ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_rounded),
                      label: Text('Light')),
                  ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_rounded),
                      label: Text('Dark')),
                ],
                selected: {mode},
                onSelectionChanged: (s) =>
                    ref.read(themeModeProvider.notifier).setMode(s.first),
              ),
            ),
          ),

          // ---- 4. Settings list --------------------------------------------
          const SliverBox(child: SectionHeader(title: 'Settings')),
          SliverBox(
            child: ScrollReveal(
              child: AppCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    _Tile(
                      icon: Icons.alarm_rounded,
                      title: 'Reminders',
                      subtitle: reminder.enabled
                          ? 'Daily at ${reminder.time.format(context)}'
                          : 'Off',
                      onTap: () => context.push(Routes.reminders),
                    ),
                    _Tile(
                      icon: Icons.watch_rounded,
                      title: 'Apple Health / Google Fit',
                      subtitle: 'Sync steps, heart rate and workouts',
                      onTap: () => context.push(Routes.health),
                    ),
                    _Tile(
                      icon: Icons.auto_awesome_rounded,
                      title: 'AI coach',
                      subtitle: 'Workout and meal plans',
                      onTap: () => context.push(Routes.coach),
                    ),
                    _Tile(
                      icon: Icons.workspace_premium_rounded,
                      title: user.isPremium
                          ? 'Manage subscription'
                          : 'Upgrade to Premium',
                      subtitle: user.isPremium
                          ? 'You have full access'
                          : 'Unlock everything',
                      onTap: () => context.push(Routes.subscription),
                    ),
                    if (user.isAdmin)
                      _Tile(
                        icon: Icons.admin_panel_settings_rounded,
                        title: 'Admin panel',
                        subtitle: 'Manage workouts and programmes',
                        onTap: () => context.push(Routes.admin),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // ---- 5. Account --------------------------------------------------
          SliverBox(
            top: 20,
            bottom: 40,
            child: ScrollReveal(
              child: Column(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => ref.read(authProvider.notifier).signOut(),
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Log out'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 54),
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('PulseFit v1.0.0', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      minTileHeight: 64,
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: context.palette.accentText),
      ),
      title: Text(title, style: theme.textTheme.titleSmall),
      subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}
