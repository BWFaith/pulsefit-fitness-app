import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_card.dart';
import '../../data/models/chat_message.dart';
import '../../providers/auth_provider.dart';
import '../../providers/coach_provider.dart';

class CoachScreen extends ConsumerStatefulWidget {
  const CoachScreen({super.key});

  @override
  ConsumerState<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends ConsumerState<CoachScreen> {
  static const int freeMessageLimit = 3;
  final _input = TextEditingController();
  final _scroll = ScrollController();

  static const _prompts = [
    'Create a workout plan',
    'Build a meal plan',
    'I feel sore - how to recover?',
    'Motivate me today',
  ];

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(_scroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    });
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    _input.clear();
    final f = ref.read(coachProvider.notifier).send(text);
    _scrollToEnd();
    await f;
    _scrollToEnd();
  }

  @override
  Widget build(BuildContext context) {
    final coach = ref.watch(coachProvider);
    final user = ref.watch(authProvider).user;
    final theme = Theme.of(context);
    final p = context.palette;
    final userCount = coach.messages.where((m) => m.isUser).length;
    final locked = !(user?.isPremium ?? false) && userCount >= freeMessageLimit;
    final pad = Responsive.sidePadding(MediaQuery.sizeOf(context).width, maxWidth: 680);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                  gradient: AppColors.violetGradient, shape: BoxShape.circle),
              child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text('AI Coach'),
          ],
        ),
        actions: [
          if (!(user?.isPremium ?? false))
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Text('${(freeMessageLimit - userCount).clamp(0, freeMessageLimit)} free left',
                    style: theme.textTheme.bodySmall),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(pad, 12, pad, 12),
              itemCount: coach.messages.length + (coach.typing ? 1 : 0),
              itemBuilder: (context, i) {
                if (i >= coach.messages.length) return const _TypingBubble();
                return _Bubble(message: coach.messages[i]);
              },
            ),
          ),
          if (coach.messages.length <= 2 && !locked)
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: pad),
                itemCount: _prompts.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (c, i) => ActionChip(
                  label: Text(_prompts[i]),
                  onPressed: () => _send(_prompts[i]),
                ),
              ),
            ),
          if (locked)
            Padding(
              padding: EdgeInsets.fromLTRB(pad, 8, pad, 0),
              child: AppCard(
                gradient: AppColors.violetGradient,
                onTap: () => context.push(Routes.subscription),
                child: Row(
                  children: [
                    const Icon(Icons.lock_rounded, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('Free messages used. Upgrade for unlimited coaching.',
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white)),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.white),
                  ],
                ),
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(pad, 10, pad, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      enabled: !locked,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: locked ? 'Upgrade to keep chatting' : 'Ask your coach...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    tooltip: 'Send',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      minimumSize: const Size(56, 56),
                    ),
                    onPressed: locked || coach.typing ? null : () => _send(_input.text),
                    icon: const Icon(Icons.arrow_upward_rounded),
                  ),
                ],
              ),
            ),
          ),
          ColoredBox(color: p.bg, child: const SizedBox(width: double.infinity, height: 0)),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;
    final mine = message.isUser;
    final maxW = MediaQuery.sizeOf(context).width * 0.82;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 18 * (1 - t)), child: child),
      ),
      child: Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          constraints: BoxConstraints(maxWidth: maxW.clamp(0, 520).toDouble()),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: mine ? AppColors.brandGradient : null,
            color: mine ? null : p.card,
            border: mine ? null : Border.all(color: p.border),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(mine ? 20 : 4),
              bottomRight: Radius.circular(mine ? 4 : 20),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message.text,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: mine ? AppColors.onPrimary : null)),
              if (message.card != null) ...[
                const SizedBox(height: 12),
                _PlanCardView(card: message.card!),
              ],
              const SizedBox(height: 6),
              Text(Fmt.time(message.time),
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: mine ? AppColors.onPrimary.withValues(alpha: 0.7) : null)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanCardView extends StatelessWidget {
  const _PlanCardView({required this.card});
  final PlanCardData card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.cardAlt,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.checklist_rounded, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(card.title, style: theme.textTheme.titleSmall)),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in card.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Icon(Icons.circle, size: 6, color: AppColors.primary),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item, style: theme.textTheme.bodyMedium)),
                ],
              ),
            ),
          if (card.footer != null) ...[
            const SizedBox(height: 8),
            Text(card.footer!, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        label: 'Coach is typing',
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: p.card,
            border: Border.all(color: p.border),
            borderRadius: BorderRadius.circular(20),
          ),
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(
                          alpha: 0.35 + 0.65 * ((_c.value * 3 - i).clamp(0.0, 1.0) *
                              (1 - (_c.value * 3 - i - 1).clamp(0.0, 1.0)))),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
