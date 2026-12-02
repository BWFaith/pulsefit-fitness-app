import 'package:flutter/material.dart';
import 'package:pulsefit/core/theme/app_colors.dart';
import 'package:pulsefit/core/utils/responsive.dart';

class StepFrame extends StatelessWidget {
  const StepFrame({
    required this.title,
    required this.subtitle,
    required this.why,
    required this.child,
  });

  final String title;
  final String subtitle;
  final String why;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pad =
        Responsive.sidePadding(MediaQuery.sizeOf(context).width, maxWidth: 560);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(pad, 28, pad, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.displaySmall),
          const SizedBox(height: 8),
          Text(subtitle,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: context.palette.muted)),
          const SizedBox(height: 28),
          child,
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded,
                  size: 18, color: context.palette.muted),
              const SizedBox(width: 8),
              Expanded(child: Text(why, style: theme.textTheme.bodySmall)),
            ],
          ),
        ],
      ),
    );
  }
}
