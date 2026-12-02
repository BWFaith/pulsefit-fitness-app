import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../data/models/enums.dart';
import '../../providers/auth_provider.dart';
import '../../providers/onboarding_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pages = PageController();
  bool _saving = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    ref.read(onboardingProvider.notifier).setStep(step);
    _pages.animateToPage(step,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic);
  }

  Future<void> _next() async {
    final s = ref.read(onboardingProvider);
    if (s.step < OnboardingState.totalSteps - 1) {
      _goTo(s.step + 1);
      return;
    }
    setState(() => _saving = true);
    await ref.read(authProvider.notifier).completeOnboarding(
          age: s.age,
          weightKg: s.weightKg,
          heightCm: s.heightCm,
          goal: s.goal,
          level: s.level,
        );
    // Router redirect moves the user to /home when onboardingDone becomes true.
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);
    final theme = Theme.of(context);
    final p = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final pad = Responsive.sidePadding(width, maxWidth: 560);
    final last = state.step == OnboardingState.totalSteps - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(pad, 12, pad, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Previous question',
                    onPressed:
                        state.step == 0 ? null : () => _goTo(state.step - 1),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(
                            begin: 0,
                            end: (state.step + 1) / OnboardingState.totalSteps),
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        builder: (c, v, _) => LinearProgressIndicator(
                          value: v,
                          minHeight: 8,
                          color: AppColors.primary,
                          backgroundColor: p.cardAlt,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text('${state.step + 1}/${OnboardingState.totalSteps}',
                      style: theme.textTheme.titleSmall),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _StepFrame(
                    title: 'How old are you?',
                    subtitle:
                        'Age helps us pick safe intensity and calorie targets.',
                    why: 'Recovery and heart-rate zones change with age.',
                    child: _NumberPicker(
                      value: state.age.toDouble(),
                      min: 14,
                      max: 80,
                      unit: 'years',
                      onChanged: (v) => ref
                          .read(onboardingProvider.notifier)
                          .setAge(v.round()),
                    ),
                  ),
                  _StepFrame(
                    title: 'What is your weight?',
                    subtitle:
                        'We use this for calorie burn and to track your progress.',
                    why: 'You can update it any time from the Progress tab.',
                    child: _NumberPicker(
                      value: state.weightKg,
                      min: 35,
                      max: 200,
                      unit: 'kg',
                      decimals: 1,
                      step: 0.5,
                      onChanged: (v) =>
                          ref.read(onboardingProvider.notifier).setWeight(v),
                    ),
                  ),
                  _StepFrame(
                    title: 'How tall are you?',
                    subtitle:
                        'Height lets us estimate your BMI and daily energy needs.',
                    why: 'Your data stays on your device unless you sync.',
                    child: _NumberPicker(
                      value: state.heightCm,
                      min: 120,
                      max: 220,
                      unit: 'cm',
                      onChanged: (v) =>
                          ref.read(onboardingProvider.notifier).setHeight(v),
                    ),
                  ),
                  _StepFrame(
                    title: 'What is your main goal?',
                    subtitle: 'Pick the one that matters most right now.',
                    why: 'This decides which plans appear on your home screen.',
                    child: Column(
                      children: [
                        for (final g in FitnessGoal.values)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _OptionCard(
                              icon: g.icon,
                              title: g.label,
                              description: g.description,
                              selected: state.goal == g,
                              onTap: () => ref
                                  .read(onboardingProvider.notifier)
                                  .setGoal(g),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _StepFrame(
                    title: 'Your experience level',
                    subtitle: 'Be honest - we will adapt as you improve.',
                    why:
                        'Beginner plans focus on form, advanced plans on intensity.',
                    child: Column(
                      children: [
                        for (final l in ExperienceLevel.values)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _OptionCard(
                              icon: Icons.signal_cellular_alt_rounded,
                              title: l.label,
                              description: l.description,
                              selected: state.level == l,
                              onTap: () => ref
                                  .read(onboardingProvider.notifier)
                                  .setLevel(l),
                            ),
                          ),
                        const SizedBox(height: 8),
                        _SummaryCard(state: state),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(pad, 8, pad, 16),
              child: GradientButton(
                label: last ? 'Build my plan' : 'Continue',
                icon: last
                    ? Icons.auto_awesome_rounded
                    : Icons.arrow_forward_rounded,
                loading: _saving,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepFrame extends StatelessWidget {
  const _StepFrame({
    required this.title,
    required this.subtitle,
    required this.why,
    required this.child,
  });

  final String title;
  final String subtitle;
  final String why;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad =
        Responsive.sidePadding(MediaQuery.sizeOf(context).width, maxWidth: 560);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(pad, 28, pad, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.displaySmall),
          const SizedBox(height: 8),
          Text(subtitle,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: context.palette.muted)),
          const SizedBox(height: 28),
          child,
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded,
                  size: 18, color: context.palette.muted),
              const SizedBox(width: 8),
              Expanded(child: Text(why, style: theme.textTheme.bodySmall)),
            ],
          ),
        ],
      ),
    );
  }
}

class _NumberPicker extends StatelessWidget {
  const _NumberPicker({
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.onChanged,
    this.decimals = 0,
    this.step = 1,
  });

  final double value;
  final double min;
  final double max;
  final String unit;
  final int decimals;
  final double step;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void nudge(double d) => onChanged((value + d).clamp(min, max).toDouble());

    return AppCard(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                tooltip: 'Decrease',
                onPressed: () => nudge(-step),
                icon: const Icon(Icons.remove_rounded),
              ),
              Expanded(
                child: Column(
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      child: FittedBox(
                        key: ValueKey(value),
                        child: Text(value.toStringAsFixed(decimals),
                            style: theme.textTheme.displayLarge
                                ?.copyWith(color: theme.colorScheme.primary)),
                      ),
                    ),
                    Text(unit, style: theme.textTheme.titleMedium),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Increase',
                onPressed: () => nudge(step),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Semantics(
            label: unit,
            value: value.toStringAsFixed(decimals),
            child: Slider(
              value: value.clamp(min, max).toDouble(),
              min: min,
              max: max,
              divisions: ((max - min) / step).round(),
              activeColor: AppColors.primary,
              onChanged: onChanged,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${min.round()} $unit', style: theme.textTheme.bodySmall),
              Text('${max.round()} $unit', style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ScrollReveal(
      child: Semantics(
        selected: selected,
        button: true,
        label: '$title. $description',
        child: AppCard(
          onTap: onTap,
          borderColor: selected ? AppColors.primary : null,
          color: selected ? AppColors.primary.withValues(alpha: 0.10) : null,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: selected ? AppColors.brandGradient : null,
                  color: selected ? null : context.palette.cardAlt,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon,
                    color:
                        selected ? AppColors.onPrimary : context.palette.muted),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(description, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: selected ? 1 : 0,
                child: const Icon(Icons.check_circle_rounded,
                    color: AppColors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.state});
  final OnboardingState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bmi = state.bmi;
    return AppCard(
      gradient: AppColors.coolGradient,
      child: Row(
        children: [
          const Icon(Icons.monitor_heart_rounded,
              color: Colors.white, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your starting point',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: Colors.white)),
                const SizedBox(height: 2),
                Text(
                  'BMI ${bmi.toStringAsFixed(1)} - ${state.weightKg.toStringAsFixed(1)} kg, ${state.heightCm.round()} cm',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
