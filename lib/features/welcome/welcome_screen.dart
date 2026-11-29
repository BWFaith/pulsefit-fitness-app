import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/animated_backdrop.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/scroll_fade_header.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  static const _features = [
    (
      Icons.fitness_center_rounded,
      'Smart workout plans',
      'Programmes matched to your goal and experience level.',
      AppColors.primary
    ),
    (
      Icons.play_circle_rounded,
      'Exercise library',
      'GIF demos and clear step-by-step instructions.',
      AppColors.violet
    ),
    (
      Icons.timer_rounded,
      'Guided timers',
      'Workout and rest timers keep every set on track.',
      AppColors.success
    ),
    (
      Icons.insights_rounded,
      'Progress tracking',
      'Weight, streaks and workouts in beautiful charts.',
      AppColors.water
    ),
    (
      Icons.restaurant_rounded,
      'Calories and water',
      'Log meals and hydration in a couple of taps.',
      AppColors.amber
    ),
    (
      Icons.auto_awesome_rounded,
      'AI coach',
      'Instant workout and meal plans built around you.',
      AppColors.rose
    ),
  ];

  static const _steps = [
    (
      '1',
      'Tell us about you',
      'Answer five quick questions about your body and goals.'
    ),
    ('2', 'Get your plan', 'We match you with the right programme for today.'),
    (
      '3',
      'Train and improve',
      'Follow along, track results and keep your streak alive.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;
    final width = MediaQuery.sizeOf(context).width;
    final cols = Responsive.columns(width - 40, minTile: 220, max: 3);

    return Scaffold(
      body: Stack(
        children: [
          // Animated hero glow sits behind the scrolling content.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.sizeOf(context).height * 0.8,
            child: const AnimatedBackdrop(),
          ),
          CustomScrollView(
            controller: _scroll,
            slivers: [
              // ---- Hero --------------------------------------------------
              SliverBox(
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * 0.72,
                  child: ScrollFadeHeader(
                    controller: _scroll,
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const ScrollReveal(
                              child: BrandMark(size: 52, showName: true)),
                          const SizedBox(height: 36),
                          ScrollReveal(
                            delay: const Duration(milliseconds: 120),
                            child: Text('Your fitness,\nfinally simple.',
                                style: theme.textTheme.displayMedium
                                    ?.copyWith(height: 1.0)),
                          ),
                          const SizedBox(height: 16),
                          ScrollReveal(
                            delay: const Duration(milliseconds: 240),
                            child: Text(
                              'Open the app, see today\'s workout, follow along and watch yourself improve.',
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(color: p.muted, fontSize: 18),
                            ),
                          ),
                          const SizedBox(height: 28),
                          ScrollReveal(
                            delay: const Duration(milliseconds: 360),
                            child: Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: const [
                                _Badge(
                                    icon: Icons.bolt_rounded,
                                    label: 'Quick workouts'),
                                _Badge(
                                    icon: Icons.auto_awesome_rounded,
                                    label: 'AI coach'),
                                _Badge(
                                    icon: Icons.watch_rounded,
                                    label: 'Health sync'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ---- Features ---------------------------------------------
              const SliverBox(
                child: SectionHeader(
                  title: 'Everything you need',
                  subtitle: 'One app for training, tracking and fuelling.',
                ),
              ),
              SliverResponsive(
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols == 1 ? 1 : 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    mainAxisExtent: cols == 1 ? 124 : 178,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final f = _features[i];
                      return StaggeredReveal(
                        index: i,
                        child: AppCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: f.$4.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(f.$1, color: f.$4),
                              ),
                              const SizedBox(height: 12),
                              Text(f.$2,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Expanded(
                                child: Text(f.$3,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: _features.length,
                  ),
                ),
              ),

              // ---- How it works -----------------------------------------
              const SliverBox(
                child: SectionHeader(
                  title: 'How it works',
                  subtitle:
                      'From download to first workout in under two minutes.',
                ),
              ),
              SliverResponsive(
                sliver: SliverList.separated(
                  itemCount: _steps.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final s = _steps[i];
                    return ScrollReveal(
                      offset: const Offset(-30, 0),
                      child: AppCard(
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                gradient: AppColors.brandGradient,
                                shape: BoxShape.circle,
                              ),
                              child: Text(s.$1,
                                  style: theme.textTheme.titleLarge
                                      ?.copyWith(color: AppColors.onPrimary)),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.$2,
                                      style: theme.textTheme.titleMedium),
                                  const SizedBox(height: 2),
                                  Text(s.$3, style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ---- Social proof -----------------------------------------
              SliverBox(
                top: 28,
                child: ScrollReveal(
                  child: AppCard(
                    gradient: AppColors.coolGradient,
                    child: Row(
                      children: [
                        for (final s in const [
                          ('4.8', 'App rating'),
                          ('120k+', 'Workouts done'),
                          ('92%', 'Keep their streak'),
                        ])
                          Expanded(
                            child: Column(
                              children: [
                                FittedBox(
                                  child: Text(s.$1,
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(color: Colors.white)),
                                ),
                                Text(s.$2,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(color: Colors.white70)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // ---- Final CTA --------------------------------------------
              SliverBox(
                top: 28,
                bottom: 160,
                child: ScrollReveal(
                  child: AppCard(
                    child: Column(
                      children: [
                        const Icon(Icons.emoji_events_rounded,
                            size: 40, color: AppColors.amber),
                        const SizedBox(height: 10),
                        Text('Ready to feel stronger?',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall),
                        const SizedBox(height: 6),
                        Text(
                            'Join free. Upgrade only if you want the AI coach and premium plans.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ---- Sticky CTA bar --------------------------------------------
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
                  padding: EdgeInsets.fromLTRB(Responsive.sidePadding(width),
                      32, Responsive.sidePadding(width), 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GradientButton(
                        label: 'Get started',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: () => context.go(Routes.signup),
                      ),
                      const SizedBox(height: 4),
                      TextButton(
                        onPressed: () => context.go(Routes.login),
                        style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48)),
                        child: Text('I already have an account',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(color: p.accentText)),
                      ),
                    ],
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

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: p.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}
