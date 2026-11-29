import 'package:flutter/material.dart';

/// Parallax/fade effect: child shifts slower than scroll and fades out as the
/// user scrolls down. Drive it with the screen's [ScrollController].
class ScrollFadeHeader extends StatelessWidget {
  const ScrollFadeHeader({
    super.key,
    required this.controller,
    required this.child,
    this.fadeDistance = 220,
    this.parallax = 0.35,
  });

  final ScrollController controller;
  final Widget child;
  final double fadeDistance;
  final double parallax;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      child: child,
      builder: (context, child) {
        final offset = controller.hasClients ? controller.offset.clamp(0, 600).toDouble() : 0.0;
        final t = (offset / fadeDistance).clamp(0.0, 1.0);
        return Opacity(
          opacity: 1 - t * 0.85,
          child: Transform.translate(
            offset: Offset(0, offset * parallax),
            child: Transform.scale(
              scale: 1 - t * 0.04,
              alignment: Alignment.topCenter,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
