import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Slowly drifting glow orbs - a cheap, GPU-friendly animated background for heroes.
class AnimatedBackdrop extends StatefulWidget {
  const AnimatedBackdrop({super.key, this.child, this.intensity = 1});

  final Widget? child;
  final double intensity;

  @override
  State<AnimatedBackdrop> createState() => _AnimatedBackdropState();
}

class _AnimatedBackdropState extends State<AnimatedBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 14))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce && _c.isAnimating) _c.stop();
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value * 2 * math.pi;
          return LayoutBuilder(builder: (context, box) {
            final w = box.maxWidth;
            final h = box.hasBoundedHeight ? box.maxHeight : 400.0;
            Widget orb(
                Color color, double size, double dx, double dy, double phase) {
              final x = dx * w + math.sin(t + phase) * w * 0.08;
              final y = dy * h + math.cos(t * 0.8 + phase) * h * 0.06;
              return Positioned(
                left: x - size / 2,
                top: y - size / 2,
                child: IgnorePointer(
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [
                        color.withValues(alpha: 0.45 * widget.intensity),
                        color.withValues(alpha: 0),
                      ]),
                    ),
                  ),
                ),
              );
            }

            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                orb(AppColors.primary, w * 0.9, 0.15, 0.2, 0),
                orb(AppColors.violet, w * 0.8, 0.9, 0.35, 2),
                orb(AppColors.success, w * 0.7, 0.4, 0.95, 4),
                if (widget.child != null) Positioned.fill(child: widget.child!),
              ],
            );
          });
        },
      ),
    );
  }
}
