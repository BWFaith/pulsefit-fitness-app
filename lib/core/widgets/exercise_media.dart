import 'package:flutter/material.dart';

import '../../data/models/exercise.dart';
import '../theme/app_colors.dart';

/// Shows an exercise GIF when `exercise.gifUrl` is set (network or asset path).
/// Falls back to a looping animated illustration so the UI never looks empty.
class ExerciseMedia extends StatelessWidget {
  const ExerciseMedia({
    super.key,
    required this.exercise,
    this.height = 220,
    this.radius = 24,
    this.heroTag,
  });

  final Exercise exercise;
  final double height;
  final double radius;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final url = exercise.gifUrl;
    Widget media;
    if (url == null || url.isEmpty) {
      media = _AnimatedFallback(exercise: exercise);
    } else if (url.startsWith('http')) {
      media = Image.network(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        loadingBuilder: (c, child, progress) =>
            progress == null ? child : _AnimatedFallback(exercise: exercise),
        errorBuilder: (c, e, s) => _AnimatedFallback(exercise: exercise),
      );
    } else {
      media = Image.asset(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (c, e, s) => _AnimatedFallback(exercise: exercise),
      );
    }

    final box = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(height: height, width: double.infinity, child: media),
    );
    return Semantics(
      image: true,
      label: 'Demonstration of ${exercise.name}',
      child: heroTag == null ? box : Hero(tag: heroTag!, child: box),
    );
  }
}

class _AnimatedFallback extends StatefulWidget {
  const _AnimatedFallback({required this.exercise});
  final Exercise exercise;

  @override
  State<_AnimatedFallback> createState() => _AnimatedFallbackState();
}

class _AnimatedFallbackState extends State<_AnimatedFallback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void initState() {
    super.initState();
    _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradient = AppColors.planGradients[widget.exercise.muscle.index %
        AppColors.planGradients.length];
    return DecoratedBox(
      decoration: BoxDecoration(gradient: gradient),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_c.value);
          return Stack(
            alignment: Alignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Container(
                  width: 90.0 + i * 54 + t * 22,
                  height: 90.0 + i * 54 + t * 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22 - i * 0.05),
                        width: 2),
                  ),
                ),
              Transform.translate(
                offset: Offset(0, -10 * t),
                child: Transform.scale(
                  scale: 1 + 0.1 * t,
                  child: Icon(widget.exercise.muscle.icon,
                      size: 64, color: Colors.white),
                ),
              ),
              Positioned(
                bottom: 14,
                left: 16,
                right: 16,
                child: Text(
                  'Add a GIF in data/mock/exercise_data.dart',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.white.withValues(alpha: 0.75)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
