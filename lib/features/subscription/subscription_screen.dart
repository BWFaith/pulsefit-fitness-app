import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/animated_backdrop.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../data/mock/misc_data.dart';
import '../../data/models/subscription_plan.dart';
import '../../providers/auth_provider.dart';
import '../../providers/subscription_provider.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  Future<void> _buy(
      BuildContext context, WidgetRef ref, SubscriptionPlan plan) async {
    final ok = await ref.read(purchaseProvider.notifier).purchase(plan);
    if (!context.mounted || !ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Welcome to PulseFit Premium!')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final selected = ref.watch(selectedPlanProvider);
    final buying = ref.watch(purchaseProvider);
    final theme = Theme.of(context);
    final p = context.palette;
    final premium = user?.isPremium ?? false;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ---- 1. Hero ------------------------------------------------
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 300,
                  child: Stack(
                    children: [
                      const Positioned.fill(child: AnimatedBackdrop()),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              IconButton.filledTonal(
                                tooltip: 'Close',
                                onPressed: () => context.pop(),
                                icon: const Icon(Icons.close_rounded),
                              ),
                              const Spacer(),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.workspace_premium_rounded,
                                        size: 44, color: AppColors.amber),
                                    const SizedBox(height: 8),
                                    Text(
                                        premium
                                            ? 'You are Premium'
                                            : 'Unlock PulseFit Premium',
                                        style: theme.textTheme.displaySmall),
                                    const SizedBox(height: 4),
                                    Text(
                                        'Train with an AI coach and every programme.',
                                        style: theme.textTheme.bodyLarge
                                            ?.copyWith(color: p.muted)),
                                    const SizedBox(height: 16),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ---- 2. Plans ------------------------------------------------
              const SliverBox(child: SectionHeader(title: 'Choose your plan')),
              SliverResponsive(
                sliver: SliverList.separated(
                  itemCount: MiscData.subscriptionPlans.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final plan = MiscData.subscriptionPlans[i];
                    final isSel = plan.id == selected.id;
                    return StaggeredReveal(
                      index: i,
                      child: Semantics(
                        selected: isSel,
                        button: true,
                        label:
                            '${plan.title} ${plan.priceLabel} per ${plan.period}',
                        child: AppCard(
                          onTap: () => ref
                              .read(selectedPlanIdProvider.notifier)
                              .state = plan.id,
                          borderColor: isSel ? AppColors.primary : null,
                          color: isSel
                              ? AppColors.primary.withValues(alpha: 0.10)
                              : null,
                          child: Row(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSel
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  border: Border.all(
                                      color:
                                          isSel ? AppColors.primary : p.border,
                                      width: 2),
                                ),
                                child: isSel
                                    ? const Icon(Icons.check_rounded,
                                        size: 16, color: AppColors.onPrimary)
                                    : null,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 8,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(plan.title,
                                            style: theme.textTheme.titleLarge),
                                        if (plan.badge != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              gradient: AppColors.brandGradient,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(plan.badge!,
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                        color:
                                                            AppColors.onPrimary,
                                                        fontWeight:
                                                            FontWeight.w700)),
                                          ),
                                      ],
                                    ),
                                    Text(plan.perMonthLabel,
                                        style: theme.textTheme.bodySmall),
                                    if (plan.saveLabel != null)
                                      Text(plan.saveLabel!,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                  color: AppColors.success,
                                                  fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(plan.priceLabel,
                                      style: theme.textTheme.headlineSmall),
                                  Text('per ${plan.period}',
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ---- 3. Features --------------------------------------------
              const SliverBox(
                  child: SectionHeader(title: 'Everything in Premium')),
              SliverBox(
                child: ScrollReveal(
                  child: AppCard(
                    child: Column(
                      children: [
                        for (final f in MiscData.premiumFeatures)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded,
                                    color: AppColors.success, size: 22),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: Text(f,
                                        style: theme.textTheme.bodyMedium)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // ---- 4. Free vs premium comparison ---------------------------
              const SliverBox(child: SectionHeader(title: 'Free vs Premium')),
              SliverBox(
                child: ScrollReveal(
                  child: AppCard(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        const _CompareRow('Feature', 'Free', 'Pro',
                            header: true),
                        const _CompareRow('Beginner plans', true, true),
                        const _CompareRow('Exercise library', true, true),
                        const _CompareRow('Progress tracking', true, true),
                        const _CompareRow('AI coach', '3 msgs', 'Unlimited'),
                        const _CompareRow('Advanced plans', false, true),
                        const _CompareRow('Health sync', false, true),
                      ],
                    ),
                  ),
                ),
              ),

              // ---- 5. FAQ --------------------------------------------------
              const SliverBox(child: SectionHeader(title: 'Questions')),
              SliverResponsive(
                sliver: SliverList.separated(
                  itemCount: MiscData.faqs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => ScrollReveal(
                    child: AppCard(
                      padding: EdgeInsets.zero,
                      child: Theme(
                        data: theme.copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          tilePadding:
                              const EdgeInsets.symmetric(horizontal: 16),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(16, 0, 16, 14),
                          expandedCrossAxisAlignment: CrossAxisAlignment.start,
                          title: Text(MiscData.faqs[i].$1,
                              style: theme.textTheme.titleSmall),
                          children: [
                            Text(MiscData.faqs[i].$2,
                                style: theme.textTheme.bodyMedium)
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverBox(
                top: 14,
                bottom: 170,
                child: Column(
                  children: [
                    TextButton(
                      onPressed: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('No previous purchases found (demo).')),
                      ),
                      child: const Text('Restore purchases'),
                    ),
                    Text(
                      'Subscriptions renew automatically until cancelled in your store account settings.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ---- Sticky CTA ----------------------------------------------------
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
                  padding: const EdgeInsets.fromLTRB(20, 30, 20, 14),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: premium
                          ? OutlineActionButton(
                              label: 'Cancel subscription (demo)',
                              onPressed: () async {
                                await ref
                                    .read(purchaseProvider.notifier)
                                    .cancel();
                              },
                            )
                          : GradientButton(
                              label: selected.isYearly
                                  ? 'Start 7-day free trial'
                                  : 'Subscribe for ${selected.priceLabel}/mo',
                              icon: Icons.bolt_rounded,
                              loading: buying,
                              onPressed: () => _buy(context, ref, selected),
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

class _CompareRow extends StatelessWidget {
  const _CompareRow(this.label, this.free, this.pro, {this.header = false});
  final String label;
  final Object free;
  final Object pro;
  final bool header;

  Widget _cell(BuildContext context, Object v) {
    final theme = Theme.of(context);
    if (v is bool) {
      return Icon(v ? Icons.check_rounded : Icons.remove_rounded,
          color: v ? AppColors.success : context.palette.muted, size: 22);
    }
    return Text('$v',
        textAlign: TextAlign.center,
        style: header
            ? theme.textTheme.titleSmall
            : theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(label,
                style: header
                    ? theme.textTheme.titleSmall
                    : theme.textTheme.bodyMedium),
          ),
          Expanded(flex: 2, child: Center(child: _cell(context, free))),
          Expanded(flex: 2, child: Center(child: _cell(context, pro))),
        ],
      ),
    );
  }
}
