import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pulsefit/core/utils/app_scroll_behavior.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/theme_provider.dart';

class PulseFitApp extends ConsumerWidget {
  const PulseFitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final mode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      scrollBehavior: const AppScrollBehavior(), // <-- add this

      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      themeMode: mode, // ThemeMode.system by default => follows the phone
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: router,
      builder: (context, child) {
        // Clamp system font scaling so layouts stay intact for accessibility sizes.
        final media = MediaQuery.of(context);
        final scaler =
            media.textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1.25);
        final dark = Theme.of(context).brightness == Brightness.dark;
        return MediaQuery(
          data: media.copyWith(textScaler: scaler),
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value:
                dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
