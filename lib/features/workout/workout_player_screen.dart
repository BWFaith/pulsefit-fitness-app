import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/exercise_media.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/progress_ring.dart';
import '../../providers/plans_provider.dart';
import '../../providers/session_provider.dart';

class WorkoutPlayerScreen extends ConsumerStatefulWidget {
  const WorkoutPlayerScreen({super.key, required this.planId, required this.dayId});
  final String planId;
  final String dayId;

  @override
  ConsumerState<WorkoutPlayerScreen> createState() => _WorkoutPlayerScreenState();
}

class _WorkoutPlayerScreenState extends ConsumerState<WorkoutPlayerScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final plan = ref.read(planByIdProvider(widget.planId));
      if (plan == null) return;
      for (final d in plan.days) {
        if (d.id == widget.dayId) {
          ref.read(sessionProvider.notifier).start(d);
          return;
        }
      }
    });
  }

  Future<void> _confirmQuit() async {
    final notifier = ref.read(sessionProvider.notifier);
    notifier.togglePause();
    final quit = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('End workout?'),
        content: const Text('Your progress for this session will not be saved.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep going')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('End')),
        ],
      ),
    );
    if (!mounted) return;
    if (quit == true) {
      notifier.quit();
      context.pop();
    } else {
      notifier.togglePause();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SessionState>(sessionProvider, (prev, next) {
      if (prev?.phase != SessionPhase.finished && next.phase == SessionPhase.finished) {
        context.pushReplacement(Routes.workoutComplete);
      }
    });

    final s = ref.watch(sessionProvider);
    final notifier = ref.read(sessionProvider.notifier);
    final theme = Theme.of(context);
    final p = context.palette;
    final step = s.step;

    if (s.day == null || step == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pad = Responsive.sidePadding(MediaQuery.sizeOf(context).width, maxWidth: 560);

    Widget body;
    switch (s.phase) {
      case SessionPhase.ready:
        body = _Countdown(
          label: 'GET READY',
          seconds: s.secondsLeft,
          total: s.phaseTotal,
          caption: step.exercise.name,
          gradient: AppColors.coolGradient,
          child: TextButton(onPressed: notifier.skipReady, child: const Text('Skip')),
        );
      case SessionPhase.work:
        body = Column(
          children: [
            ExerciseMedia(exercise: step.exercise, height: 210, radius: 28),
            const SizedBox(height: 18),
            Text(step.exercise.name,
                textAlign: TextAlign.center, style: theme.textTheme.displaySmall),
            const SizedBox(height: 4),
            Text('Set ${s.setIndex + 1} of ${step.sets}',
                style: theme.textTheme.titleMedium?.copyWith(color: p.accentText)),
            const SizedBox(height: 18),
            if (step.isTimed)
              ProgressRing(
                value: 1 - (s.secondsLeft / s.phaseTotal),
                size: 170,
                stroke: 14,
                duration: const Duration(milliseconds: 900),
                child: Text(Fmt.duration(s.secondsLeft), style: theme.textTheme.displaySmall),
              )
            else ...[
              Text('${step.reps}', style: theme.textTheme.displayLarge?.copyWith(
                  color: theme.colorScheme.primary, fontSize: 84)),
              Text('reps', style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text('Set time ${Fmt.duration(s.workSeconds)}', style: theme.textTheme.bodySmall),
              const SizedBox(height: 20),
              GradientButton(
                label: 'Set done',
                icon: Icons.check_rounded,
                onPressed: () => notifier.completeSet(),
              ),
            ],
            const SizedBox(height: 18),
            _Instruction(text: step.exercise.instructions.first),
          ],
        );
      case SessionPhase.rest:
        final next = s.upNext;
        body = Column(
          children: [
            _Countdown(
              label: 'REST',
              seconds: s.secondsLeft,
              total: s.phaseTotal,
              caption: 'Breathe and shake it out',
              gradient: AppColors.greenGradient,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => notifier.addRest(15),
                    child: const Text('+15s'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(onPressed: notifier.skipRest, child: const Text('Skip rest')),
                ],
              ),
            ),
            if (next != null) ...[
              const SizedBox(height: 22),
              AppCard(
                child: Row(
                  children: [
                    Icon(next.step.exercise.muscle.icon, color: p.accentText),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('UP NEXT', style: theme.textTheme.bodySmall),
                          Text(next.step.exercise.name, style: theme.textTheme.titleMedium),
                          Text('Set ${next.setNumber} - ${next.step.prescription}',
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      case SessionPhase.finished:
        body = const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(pad - 12 < 0 ? 8 : pad - 12, 8, pad - 12 < 0 ? 8 : pad - 12, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'End workout',
                    onPressed: _confirmQuit,
                    icon: const Icon(Icons.close_rounded),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(s.day!.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall),
                        Text(
                            'Exercise ${s.stepIndex + 1}/${s.day!.steps.length} - ${Fmt.duration(s.elapsed)}',
                            style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: s.paused ? 'Resume' : 'Pause',
                    onPressed: notifier.togglePause,
                    icon: Icon(s.paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: s.overallProgress),
                  duration: const Duration(milliseconds: 500),
                  builder: (c, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 8,
                    color: AppColors.primary,
                    backgroundColor: p.cardAlt,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(pad, 20, pad, 24),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: KeyedSubtree(
                        key: ValueKey('${s.phase}-${s.stepIndex}-${s.setIndex}'),
                        child: body,
                      ),
                    ),
                  ),
                  if (s.paused)
                    Positioned.fill(
                      child: ColoredBox(
                        color: p.bg.withValues(alpha: 0.88),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.pause_circle_rounded,
                                  size: 72, color: AppColors.primary),
                              const SizedBox(height: 12),
                              Text('Paused', style: theme.textTheme.headlineMedium),
                              const SizedBox(height: 16),
                              GradientButton(
                                label: 'Resume',
                                expanded: false,
                                icon: Icons.play_arrow_rounded,
                                onPressed: notifier.togglePause,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (s.phase == SessionPhase.work || s.phase == SessionPhase.rest)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextButton.icon(
                  onPressed: notifier.skipExercise,
                  icon: const Icon(Icons.skip_next_rounded),
                  label: const Text('Skip exercise'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown({
    required this.label,
    required this.seconds,
    required this.total,
    required this.caption,
    required this.gradient,
    required this.child,
  });

  final String label;
  final int seconds;
  final int total;
  final String caption;
  final Gradient gradient;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        const SizedBox(height: 20),
        Text(label, style: theme.textTheme.titleMedium?.copyWith(letterSpacing: 3)),
        const SizedBox(height: 20),
        Semantics(
          liveRegion: true,
          label: '$label $seconds seconds',
          child: ProgressRing(
            value: total == 0 ? 0 : seconds / total,
            size: 240,
            stroke: 16,
            gradient: gradient,
            duration: const Duration(milliseconds: 900),
            child: Text('$seconds',
                style: theme.textTheme.displayLarge?.copyWith(fontSize: 88)),
          ),
        ),
        const SizedBox(height: 20),
        Text(caption, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
        const SizedBox(height: 14),
        child,
      ],
    );
  }
}

class _Instruction extends StatelessWidget {
  const _Instruction({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, size: 20, color: AppColors.amber),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
