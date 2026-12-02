import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Breakpoints + helpers so every screen adapts from small phones to tablets.
class Responsive {
  Responsive._();

  static const double tabletBreakpoint = 720;
  static const double desktopBreakpoint = 1100;
  static const double maxContentWidth = 760;

  static bool isTablet(BuildContext c) =>
      MediaQuery.sizeOf(c).width >= tabletBreakpoint;
  static bool isCompact(BuildContext c) => MediaQuery.sizeOf(c).width < 360;

  /// Horizontal page padding that centres content on wide screens.
  static double sidePadding(double width,
          {double maxWidth = maxContentWidth}) =>
      math.max(20, (width - maxWidth) / 2);

  /// How many columns fit [width] when each tile needs at least [minTile].
  static int columns(double width, {double minTile = 160, int max = 4}) =>
      (width / minTile).floor().clamp(1, max).toInt();
}
