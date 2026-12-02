import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/progress_models.dart';

/// Animated weight line chart drawn with CustomPainter (no chart package needed).
class WeightLineChart extends StatelessWidget {
  const WeightLineChart({super.key, required this.entries, this.height = 190});
  final List<WeightEntry> entries;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final label = Theme.of(context).textTheme.bodySmall!;
    return Semantics(
      label: entries.isEmpty
          ? 'No weight data'
          : 'Weight chart, latest ${entries.last.kg} kilograms',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1200),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => CustomPaint(
          size: Size(double.infinity, height),
          painter: _LinePainter(entries, t, p, label),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.entries, this.t, this.palette, this.labelStyle);
  final List<WeightEntry> entries;
  final double t;
  final AppPalette palette;
  final TextStyle labelStyle;

  void _text(Canvas c, String s, Offset o, {bool right = false}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    c.save();
    c.translate(right ? o.dx - tp.width : o.dx, o.dy - tp.height / 2);
    tp.paint(c, Offset.zero);
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (entries.length < 2) return;
    const left = 38.0, bottom = 22.0, top = 8.0;
    final w = size.width - left;
    final h = size.height - bottom - top;
    final values = entries.map((e) => e.kg).toList();
    var minV = values.reduce((a, b) => a < b ? a : b) - 0.5;
    var maxV = values.reduce((a, b) => a > b ? a : b) + 0.5;
    if (maxV - minV < 1) maxV = minV + 1;

    final grid = Paint()
      ..color = palette.border
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = top + h * i / 3;
      canvas.drawLine(Offset(left, y), Offset(size.width, y), grid);
      final v = maxV - (maxV - minV) * i / 3;
      _text(canvas, v.toStringAsFixed(1), Offset(left - 6, y), right: true);
    }

    Offset pt(int i) => Offset(
          left + w * i / (entries.length - 1),
          top + h * (1 - (values[i] - minV) / (maxV - minV)),
        );

    final path = Path()..moveTo(pt(0).dx, pt(0).dy);
    for (var i = 1; i < entries.length; i++) {
      final a = pt(i - 1), b = pt(i);
      final mx = (a.dx + b.dx) / 2;
      path.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
    }

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, left + w * t + 6, size.height));

    final fill = Path.from(path)
      ..lineTo(pt(entries.length - 1).dx, top + h)
      ..lineTo(pt(0).dx, top + h)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withValues(alpha: 0.3),
            AppColors.primary.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(left, top, w, h)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..color = AppColors.primary,
    );
    for (var i = 0; i < entries.length; i++) {
      canvas.drawCircle(pt(i), 5, Paint()..color = palette.card);
      canvas.drawCircle(pt(i), 3.2, Paint()..color = AppColors.primary);
    }
    canvas.restore();

    // x labels: first / middle / last
    for (final i in {0, entries.length ~/ 2, entries.length - 1}) {
      final tp = TextPainter(
        text: TextSpan(text: Fmt.shortDate(entries[i].date), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (pt(i).dx - tp.width / 2).clamp(0.0, size.width - tp.width);
      tp.paint(canvas, Offset(x, size.height - tp.height));
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) =>
      old.t != t || old.entries != entries || old.palette != palette;
}

/// Weekly workout count bars.
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({super.key, required this.counts, this.goal = 4});
  final List<int> counts;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;
    final maxV = [goal, ...counts].reduce((a, b) => a > b ? a : b).toDouble();
    return SizedBox(
      height: 170,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < counts.length; i++)
            Expanded(
              child: Semantics(
                label: 'Week ${i + 1}: ${counts[i]} workouts',
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text('${counts[i]}', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: counts[i] / maxV),
                      duration: Duration(milliseconds: 600 + i * 90),
                      curve: Curves.easeOutBack,
                      builder: (context, v, _) => Container(
                        height: 110 * v.clamp(0.0, 1.0) + 4,
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        decoration: BoxDecoration(
                          gradient: i == counts.length - 1
                              ? AppColors.brandGradient
                              : null,
                          color: i == counts.length - 1 ? null : p.cardAlt,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(i == counts.length - 1 ? 'Now' : 'W${i + 1}',
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 5-week activity heat map.
class ActivityHeatmap extends StatelessWidget {
  const ActivityHeatmap({super.key, required this.days, this.weeks = 5});
  final Set<DateTime> days;
  final int weeks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;
    final today = Fmt.dayOnly(DateTime.now());
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final start = monday.subtract(Duration(days: 7 * (weeks - 1)));

    return Column(
      children: [
        Row(
          children: [
            for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
              Expanded(
                  child:
                      Center(child: Text(d, style: theme.textTheme.bodySmall))),
          ],
        ),
        const SizedBox(height: 8),
        for (var w = 0; w < weeks; w++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                for (var d = 0; d < 7; d++)
                  Expanded(
                    child: Builder(builder: (context) {
                      final date = start.add(Duration(days: w * 7 + d));
                      final future = date.isAfter(today);
                      final done = days.contains(date);
                      return AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                          margin: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            gradient: done ? AppColors.brandGradient : null,
                            color: done
                                ? null
                                : (future ? Colors.transparent : p.cardAlt),
                            borderRadius: BorderRadius.circular(8),
                            border: date == today
                                ? Border.all(color: AppColors.primary, width: 2)
                                : null,
                          ),
                        ),
                      );
                    }),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
