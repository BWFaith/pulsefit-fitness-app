import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/animated_backdrop.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/scroll_reveal.dart';

/// Shared layout for login + signup: animated header, form area, footer.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.onBack,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final pad = Responsive.sidePadding(width, maxWidth: 520);

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 360,
              child: AnimatedBackdrop(intensity: 0.8),
            ),
            CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(pad, 0, pad, 40),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, bottom: 24),
                          child: Row(
                            children: [
                              if (onBack != null)
                                IconButton.filledTonal(
                                  tooltip: 'Back',
                                  onPressed: onBack,
                                  icon: const Icon(Icons.arrow_back_rounded),
                                ),
                              const Spacer(),
                              const BrandMark(size: 40),
                            ],
                          ),
                        ),
                      ),
                      ScrollReveal(
                        child: Text(title, style: theme.textTheme.displaySmall),
                      ),
                      const SizedBox(height: 6),
                      ScrollReveal(
                        delay: const Duration(milliseconds: 100),
                        child: Text(subtitle,
                            style: theme.textTheme.bodyLarge
                                ?.copyWith(color: context.palette.muted)),
                      ),
                      const SizedBox(height: 28),
                      ...children,
                    ]),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Row(
        children: [
          Expanded(child: Divider(color: p.border)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text('or continue with', style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(child: Divider(color: p.border)),
        ],
      ),
    );
  }
}

class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.danger.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.danger),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}

class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key, required this.onPressed, this.loading = false});
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 56),
          side: BorderSide(color: p.border, width: 1.4),
          backgroundColor: p.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Text('G',
                  style: TextStyle(
                      color: Color(0xFF4285F4),
                      fontWeight: FontWeight.w800,
                      fontSize: 16)),
            ),
            const SizedBox(width: 12),
            Text('Continue with Google', style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
      ),
    );
  }
}

class BenefitRow extends StatelessWidget {
  const BenefitRow({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.lock_rounded, 'Private by design'),
      (Icons.sync_rounded, 'Syncs across devices'),
      (Icons.bolt_rounded, 'Free to start'),
    ];
    final theme = Theme.of(context);
    return ScrollReveal(
      child: Row(
        children: [
          for (final i in items)
            Expanded(
              child: Column(
                children: [
                  Icon(i.$1, color: context.palette.accentText),
                  const SizedBox(height: 6),
                  Text(i.$2,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String? validateEmail(String? v) {
  final value = (v ?? '').trim();
  if (value.isEmpty) return 'Enter your email address';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  return ok ? null : 'That email does not look right';
}

String? validatePassword(String? v) {
  if ((v ?? '').isEmpty) return 'Enter your password';
  if (v!.length < 6) return 'Use at least 6 characters';
  return null;
}
