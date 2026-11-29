import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/choice_pill.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../core/widgets/stat_tile.dart';
import '../../providers/progress_provider.dart';
import '../../providers/session_provider.dart';

class WorkoutCompleteScreen extends ConsumerStatefulWidget {
  const WorkoutCompleteScreen({super.key});

  @override
  ConsumerState<WorkoutCompleteScreen> createState() =>
      _WorkoutCompleteScreenState();
}

class _WorkoutCompleteScreenState extends ConsumerState<WorkoutCompleteScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2200))
    ..forward();
  String _effort = 'Just right';

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  void _finish() {
    ref.read(sessionProvider.notifier).quit();
    context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(sessionProvider);
    final progress = ref.watch(progressProvider);
    final theme = Theme.of(context);
    final p = context.palette;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish();
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            // ---- 1. Celebration -----------------------------------------
            SliverBox(
              child: SafeArea(
                bottom: false,
                child: SizedBox(
                  height: 300,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _burst,
                          builder: (c, _) => CustomPaint(
                              painter: _ConfettiPainter(_burst.value)),
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ScaleTransition(
                            scale: CurvedAnimation(
                                parent: _burst, curve: Curves.elasticOut),
                            child: Container(
                              padding: const EdgeInsets.all(26),
                              decoration: const BoxDecoration(
                                  gradient: AppColors.brandGradient,
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.emoji_events_rounded,
                                  size: 64, color: AppColors.onPrimary),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text('Workout complete!',
                              style: theme.textTheme.displaySmall),
                          Text(s.day?.title ?? 'Great session',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: p.muted)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ---- 2. Stats ------------------------------------------------
            SliverBox(
              top: 8,
              child: ScrollReveal(
                child: Row(
                  children: [
                    Expanded(
                        child: StatTile(
                            icon: Icons.timer_rounded,
                            label: 'Duration',
                            value: Fmt.duration(s.elapsed))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: StatTile(
                            icon: Icons.local_fire_department_rounded,
                            color: AppColors.rose,
                            label: 'Calories',
                            value: '${s.calories}')),
                    const SizedBox(width: 12),
                    Expanded(
                        child: StatTile(
                            icon: Icons.format_list_numbered_rounded,
                            color: AppColors.success,
                            label: 'Sets',
                            value: '${s.completedSets}')),
                  ],
                ),
              ),
            ),

            // ---- 3. Streak -----------------------------------------------
            SliverBox(
              top: 16,
              child: ScrollReveal(
                child: AppCard(
                  gradient: AppColors.brandGradient,
                  child: Row(
                    children: [
                      const Icon(Icons.local_fire_department_rounded,
                          size: 40, color: AppColors.onPrimary),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${progress.currentStreak}-day streak',
                                style: theme.textTheme.headlineSmall
                                    ?.copyWith(color: AppColors.onPrimary)),
                            Text('${progress.totalWorkouts} workouts all time',
                                style: theme.textTheme.bodyMedium
                                    ?.copyWith(color: AppColors.onPrimary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ---- 4. Effort rating ---------------------------------------
            const SliverBox(child: SectionHeader(title: 'How did it feel?')),
            SliverBox(
              child: ScrollReveal(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final e in const [
                      'Too easy',
                      'Just right',
                      'Hard',
                      'Brutal'
                    ])
                      ChoicePill(
                          label: e,
                          selected: _effort == e,
                          onTap: () => setState(() => _effort = e)),
                  ],
                ),
              ),
            ),

            // ---- 5. Next steps ------------------------------------------
            SliverBox(
              top: 28,
              bottom: 40,
              child: Column(
                children: [
                  GradientButton(
                      label: 'Done',
                      icon: Icons.check_rounded,
                      onPressed: _finish),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      ref.read(sessionProvider.notifier).quit();
                      context.go(Routes.progress);
                    },
                    child: const Text('View my progress'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);
  final double t;

  static const _colors = [
    AppColors.primary,
    AppColors.amber,
    AppColors.success,
    AppColors.water,
    AppColors.violet,
    AppColors.rose,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    final center = Offset(size.width / 2, size.height * 0.42);
    for (var i = 0; i < 46; i++) {
      final angle = rnd.nextDouble() * 2 * math.pi;
      final speed = 80 + rnd.nextDouble() * 170;
      final eased = Curves.easeOutCubic.transform(t);
      final pos = center +
          Offset(math.cos(angle) * speed * eased,
              math.sin(angle) * speed * eased + 90 * t * t);
      final paint = Paint()
        ..color = _colors[i % _colors.length]
            .withValues(alpha: (1 - t).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle + t * 6);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(-4, -2, 9, 5), const Radius.circular(2)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}
