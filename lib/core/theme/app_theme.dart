import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final p = isDark ? AppPalette.dark : AppPalette.light;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.success,
      onSecondary: AppColors.onPrimary,
      error: AppColors.danger,
      onError: Colors.white,
      surface: p.card,
      onSurface: p.text,
      surfaceContainerHighest: p.cardAlt,
      outline: p.border,
    );

    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final body = GoogleFonts.barlowTextTheme(base.textTheme).apply(
      bodyColor: p.text,
      displayColor: p.text,
    );

    TextStyle display(TextStyle? s, {required double size}) =>
        GoogleFonts.barlowCondensed(
          textStyle: s,
          fontSize: size,
          fontWeight: FontWeight.w700,
          color: p.text,
          letterSpacing: 0.2,
        );

    final textTheme = body.copyWith(
      displayLarge: display(body.displayLarge, size: 56),
      displayMedium: display(body.displayMedium, size: 44),
      displaySmall: display(body.displaySmall, size: 36),
      headlineLarge: display(body.headlineLarge, size: 34),
      headlineMedium: display(body.headlineMedium, size: 30),
      headlineSmall: display(body.headlineSmall, size: 26),
      titleLarge: display(body.titleLarge, size: 24),
      titleMedium: GoogleFonts.barlow(
          fontSize: 17, fontWeight: FontWeight.w600, color: p.text),
      titleSmall: GoogleFonts.barlow(
          fontSize: 15, fontWeight: FontWeight.w600, color: p.text),
      bodyLarge: GoogleFonts.barlow(fontSize: 16, height: 1.5, color: p.text),
      bodyMedium: GoogleFonts.barlow(fontSize: 15, height: 1.5, color: p.text),
      bodySmall: GoogleFonts.barlow(fontSize: 13, height: 1.4, color: p.muted),
      labelLarge: GoogleFonts.barlow(
          fontSize: 16, fontWeight: FontWeight.w700, color: p.text),
    );

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c, width: w),
        );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bg,
      canvasColor: p.bg,
      textTheme: textTheme,
      splashFactory: InkRipple.splashFactory,
      dividerColor: p.border,
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: p.text,
        titleTextStyle: textTheme.titleLarge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.card,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        labelStyle: TextStyle(color: p.muted),
        hintStyle: TextStyle(color: p.muted),
        border: border(p.border),
        enabledBorder: border(p.border),
        focusedBorder: border(AppColors.primary, 2),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger, 2),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.barlow(
              fontSize: 12, fontWeight: FontWeight.w600, color: p.muted),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: p.card,
        indicatorColor: AppColors.primary.withValues(alpha: 0.18),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? p.cardAlt : const Color(0xFF0F172A),
        contentTextStyle: GoogleFonts.barlow(color: Colors.white, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? AppColors.onPrimary : p.muted),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? AppColors.primary : p.cardAlt),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
    );
  }
}
