import 'package:flutter/material.dart';

/// Raw brand colours. Widgets should prefer [AppPalette] (via `context.palette`)
/// so that light / dark mode is handled in one place.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFFF97316); // energy orange
  static const Color primaryDeep = Color(0xFFEA580C);
  static const Color amber = Color(0xFFFBBF24);
  static const Color success = Color(0xFF22C55E); // success green
  static const Color water = Color(0xFF38BDF8);
  static const Color violet = Color(0xFFA78BFA);
  static const Color rose = Color(0xFFFB7185);
  static const Color danger = Color(0xFFEF4444);
  static const Color onPrimary = Color(0xFF0F172A); // dark on orange = ~7:1 contrast

  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFFF97316), Color(0xFFFBBF24)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient coolGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF38BDF8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF84CC16)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient violetGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFFEC4899)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const List<LinearGradient> planGradients = [
    brandGradient,
    coolGradient,
    greenGradient,
    violetGradient,
  ];
}

/// Semantic colour tokens for the current brightness.
class AppPalette {
  const AppPalette({
    required this.bg,
    required this.card,
    required this.cardAlt,
    required this.border,
    required this.text,
    required this.muted,
    required this.accentText,
    required this.shadow,
  });

  final Color bg;
  final Color card;
  final Color cardAlt;
  final Color border;
  final Color text;
  final Color muted;
  final Color accentText;
  final Color shadow;

  static const AppPalette dark = AppPalette(
    bg: Color(0xFF0B0E14),
    card: Color(0xFF151A23),
    cardAlt: Color(0xFF1D2330),
    border: Color(0xFF273041),
    text: Color(0xFFF5F7FA),
    muted: Color(0xFF9AA6B8),
    accentText: Color(0xFFFB923C),
    shadow: Color(0x66000000),
  );

  static const AppPalette light = AppPalette(
    bg: Color(0xFFF6F7FB),
    card: Color(0xFFFFFFFF),
    cardAlt: Color(0xFFEEF1F7),
    border: Color(0xFFE1E6EF),
    text: Color(0xFF0F172A),
    muted: Color(0xFF5B677A),
    accentText: Color(0xFFC2410C),
    shadow: Color(0x1A0F172A),
  );
}

extension PaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
