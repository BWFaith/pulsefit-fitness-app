import 'package:flutter/material.dart';

import '../utils/responsive.dart';

/// Centres a sliver in a max-width column and adds side padding.
/// Lets one layout work on phones, foldables and tablets.
class SliverResponsive extends StatelessWidget {
  const SliverResponsive({
    super.key,
    required this.sliver,
    this.maxWidth = Responsive.maxContentWidth,
    this.top = 0,
    this.bottom = 0,
  });

  final Widget sliver;
  final double maxWidth;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final pad = Responsive.sidePadding(constraints.crossAxisExtent, maxWidth: maxWidth);
        return SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, top, pad, bottom),
          sliver: sliver,
        );
      },
    );
  }
}

/// A box child placed in a responsive centred column.
class SliverBox extends StatelessWidget {
  const SliverBox({
    super.key,
    required this.child,
    this.maxWidth = Responsive.maxContentWidth,
    this.top = 0,
    this.bottom = 0,
  });

  final Widget child;
  final double maxWidth;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return SliverResponsive(
      maxWidth: maxWidth,
      top: top,
      bottom: bottom,
      sliver: SliverToBoxAdapter(child: child),
    );
  }
}

/// Fixed spacer sliver.
class SliverGap extends StatelessWidget {
  const SliverGap(this.height, {super.key});
  final double height;

  @override
  Widget build(BuildContext context) =>
      SliverToBoxAdapter(child: SizedBox(height: height));
}
