import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Rounded surface used for almost every block in the app.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.gradient,
    this.color,
    this.radius = 24,
    this.borderColor,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;
  final double radius;
  final Color? borderColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final shape = BorderRadius.circular(radius);

    Widget content = Ink(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? p.card) : null,
        gradient: gradient,
        borderRadius: shape,
        border: gradient == null
            ? Border.all(color: borderColor ?? p.border)
            : null,
        boxShadow: [
          BoxShadow(
              color: p.shadow, blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );

    content = Material(
      color: Colors.transparent,
      borderRadius: shape,
      child: onTap == null
          ? content
          : InkWell(
              borderRadius: shape,
              onTap: onTap,
              child: content,
            ),
    );

    if (semanticLabel != null) {
      content = Semantics(
          label: semanticLabel, button: onTap != null, child: content);
    }
    return content;
  }
}
