import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/widgets/animated_backdrop.dart';
import '../../core/widgets/brand_mark.dart';
import '../../providers/auth_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))
    ..forward();
  Timer? _timer;
  bool _minTimeElapsed = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2200), () {
      _minTimeElapsed = true;
      _leaveIfReady();
    });
  }

  void _leaveIfReady() {
    if (!mounted || !_minTimeElapsed) return;
    final auth = ref.read(authProvider);
    if (auth.status == AuthStatus.unknown) return;
    final target = !auth.isSignedIn
        ? Routes.welcome
        : (auth.needsOnboarding ? Routes.onboarding : Routes.home);
    context.go(target);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (_, __) => _leaveIfReady());
    final theme = Theme.of(context);
    final scale = CurvedAnimation(parent: _intro, curve: Curves.elasticOut);
    final fade = CurvedAnimation(
        parent: _intro, curve: const Interval(0.3, 1, curve: Curves.easeOut));

    return Scaffold(
      body: AnimatedBackdrop(
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(scale: scale, child: const BrandMark(size: 96)),
                const SizedBox(height: 28),
                FadeTransition(
                  opacity: fade,
                  child: Column(
                    children: [
                      Text(AppConstants.appName,
                          style: theme.textTheme.displayMedium),
                      const SizedBox(height: 6),
                      Text(AppConstants.tagline,
                          style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 36),
                      SizedBox(
                        width: 120,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: const LinearProgressIndicator(minHeight: 4),
                        ),
                      ),
                    ],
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
