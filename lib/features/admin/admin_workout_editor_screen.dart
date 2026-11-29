import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/choice_pill.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../data/mock/exercise_data.dart';
import '../../data/models/enums.dart';
import '../../data/models/exercise.dart';
import '../../data/models/workout_plan.dart';
import '../../providers/plans_provider.dart';

class _DayDraft {
  _DayDraft(
      {required this.id,
      String title = '',
      String focus = '',
      List<WorkoutStep>? steps})
      : title = TextEditingController(text: title),
        focus = TextEditingController(text: focus),
        steps = steps ?? [];

  final String id;
  final TextEditingController title;
  final TextEditingController focus;
  final List<WorkoutStep> steps;

  void dispose() {
    title.dispose();
    focus.dispose();
  }
}

class AdminWorkoutEditorScreen extends ConsumerStatefulWidget {
  const AdminWorkoutEditorScreen({super.key, required this.planId});
  final String planId; // 'new' to create

  @override
  ConsumerState<AdminWorkoutEditorScreen> createState() =>
      _AdminWorkoutEditorScreenState();
}

class _AdminWorkoutEditorScreenState
    extends ConsumerState<AdminWorkoutEditorScreen> {
  static const _timedIds = {
    'plank',
    'superman',
    'mountain_climber',
    'high_knees',
    'jumping_jacks'
  };

  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _subtitle = TextEditingController();
  ExperienceLevel _level = ExperienceLevel.beginner;
  FitnessGoal _goal = FitnessGoal.stayFit;
  int _weeks = 4;
  bool _premium = false;
  bool _published = true;
  int _gradient = 0;
  final List<_DayDraft> _days = [];
  late final String _id;
  bool _isNew = true;

  @override
  void initState() {
    super.initState();
    final existing = widget.planId == 'new'
        ? null
        : ref.read(planByIdProvider(widget.planId));
    if (existing == null) {
      _id = 'plan_${DateTime.now().millisecondsSinceEpoch}';
      _days.add(_DayDraft(id: '${_id}_1', title: 'Day 1'));
    } else {
      _isNew = false;
      _id = existing.id;
      _title.text = existing.title;
      _subtitle.text = existing.subtitle;
      _level = existing.level;
      _goal = existing.goal;
      _weeks = existing.weeks;
      _premium = existing.isPremium;
      _published = existing.published;
      _gradient = existing.gradientIndex;
      for (final d in existing.days) {
        _days.add(_DayDraft(
            id: d.id, title: d.title, focus: d.focus, steps: [...d.steps]));
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    for (final d in _days) {
      d.dispose();
    }
    super.dispose();
  }

  Future<void> _pickExercise(_DayDraft day) async {
    final picked = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      builder: (c) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        builder: (c, scroll) => ListView.builder(
          controller: scroll,
          itemCount: ExerciseData.all.length,
          itemBuilder: (c, i) {
            final e = ExerciseData.all[i];
            return ListTile(
              minTileHeight: 56,
              leading: Icon(e.muscle.icon),
              title: Text(e.name),
              subtitle: Text('${e.muscle.label} - ${e.equipment}'),
              onTap: () => Navigator.pop(c, e),
            );
          },
        ),
      ),
    );
    if (picked == null) return;
    setState(() {
      day.steps.add(WorkoutStep(
        exercise: picked,
        sets: 3,
        reps: 12,
        durationSeconds: _timedIds.contains(picked.id) ? 30 : 0,
      ));
    });
  }

  void _save() {
    final valid = _formKey.currentState!.validate();
    final hasSteps = _days.isNotEmpty && _days.every((d) => d.steps.isNotEmpty);
    if (!valid) return;
    if (!hasSteps) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Every day needs at least one exercise.')),
      );
      return;
    }
    final plan = WorkoutPlan(
      id: _id,
      title: _title.text.trim(),
      subtitle: _subtitle.text.trim(),
      level: _level,
      goal: _goal,
      weeks: _weeks,
      isPremium: _premium,
      published: _published,
      gradientIndex: _gradient,
      days: [
        for (final d in _days)
          WorkoutDay(
            id: d.id,
            title: d.title.text.trim().isEmpty
                ? 'Workout day'
                : d.title.text.trim(),
            focus:
                d.focus.text.trim().isEmpty ? 'Full body' : d.focus.text.trim(),
            steps: List.of(d.steps),
          ),
      ],
    );
    ref.read(plansProvider.notifier).upsert(plan);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = context.palette;

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: _formKey,
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              // ---- 1. Header ------------------------------------------------
              SliverBox(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Back',
                          onPressed: () => context.pop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(_isNew ? 'New plan' : 'Edit plan',
                              style: theme.textTheme.headlineMedium),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ---- 2. Basics ------------------------------------------------
              const SliverBox(child: SectionHeader(title: 'Basics')),
              SliverBox(
                child: AppCard(
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _title,
                        textCapitalization: TextCapitalization.words,
                        decoration:
                            const InputDecoration(labelText: 'Plan title'),
                        validator: (v) => (v ?? '').trim().length < 3
                            ? 'Enter a title (3+ characters)'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _subtitle,
                        decoration: const InputDecoration(
                            labelText: 'Short description'),
                        validator: (v) => (v ?? '').trim().isEmpty
                            ? 'Add a short description'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),

              // ---- 3. Level / goal / settings -------------------------------
              const SliverBox(child: SectionHeader(title: 'Targeting')),
              SliverBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Level', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final l in ExperienceLevel.values)
                        ChoicePill(
                            label: l.label,
                            selected: _level == l,
                            onTap: () => setState(() => _level = l)),
                    ]),
                    const SizedBox(height: 16),
                    Text('Goal', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final g in FitnessGoal.values)
                        ChoicePill(
                            label: g.label,
                            icon: g.icon,
                            selected: _goal == g,
                            onTap: () => setState(() => _goal = g)),
                    ]),
                    const SizedBox(height: 16),
                    Text('Card colour', style: theme.textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (var i = 0; i < AppColors.planGradients.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Semantics(
                              button: true,
                              selected: _gradient == i,
                              label: 'Colour option ${i + 1}',
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => setState(() => _gradient = i),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.planGradients[i],
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: _gradient == i
                                            ? p.text
                                            : Colors.transparent,
                                        width: 3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SliverBox(
                top: 16,
                child: AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                              child: Text('Duration (weeks)',
                                  style: theme.textTheme.titleSmall)),
                          IconButton(
                            tooltip: 'Fewer weeks',
                            onPressed: () => setState(() =>
                                _weeks = (_weeks - 1).clamp(1, 24).toInt()),
                            icon:
                                const Icon(Icons.remove_circle_outline_rounded),
                          ),
                          Text('$_weeks', style: theme.textTheme.titleLarge),
                          IconButton(
                            tooltip: 'More weeks',
                            onPressed: () => setState(() =>
                                _weeks = (_weeks + 1).clamp(1, 24).toInt()),
                            icon: const Icon(Icons.add_circle_outline_rounded),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Premium only'),
                        value: _premium,
                        onChanged: (v) => setState(() => _premium = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Published'),
                        subtitle:
                            const Text('Hidden plans are not shown to users'),
                        value: _published,
                        onChanged: (v) => setState(() => _published = v),
                      ),
                    ],
                  ),
                ),
              ),

              // ---- 4. Days + exercises --------------------------------------
              const SliverBox(
                child: SectionHeader(
                    title: 'Workout days',
                    subtitle: 'Add exercises with sets and reps'),
              ),
              SliverResponsive(
                sliver: SliverList.separated(
                  itemCount: _days.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, i) {
                    final day = _days[i];
                    return ScrollReveal(
                      child: AppCard(
                        key: ObjectKey(day),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                    child: Text('Day ${i + 1}',
                                        style: theme.textTheme.titleMedium)),
                                if (_days.length > 1)
                                  IconButton(
                                    tooltip: 'Remove day',
                                    onPressed: () =>
                                        setState(() => _days.removeAt(i)),
                                    icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: AppColors.danger),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: day.title,
                              decoration:
                                  const InputDecoration(labelText: 'Day title'),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: day.focus,
                              decoration: const InputDecoration(
                                  labelText: 'Focus (e.g. Legs)'),
                            ),
                            const SizedBox(height: 12),
                            for (var s = 0; s < day.steps.length; s++)
                              _StepRow(
                                step: day.steps[s],
                                onChanged: (n) =>
                                    setState(() => day.steps[s] = n),
                                onRemove: () =>
                                    setState(() => day.steps.removeAt(s)),
                              ),
                            const SizedBox(height: 6),
                            OutlinedButton.icon(
                              onPressed: () => _pickExercise(day),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Add exercise'),
                              style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(48, 48)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              SliverBox(
                top: 14,
                child: TextButton.icon(
                  onPressed: () => setState(() => _days.add(_DayDraft(
                      id: '${_id}_${_days.length + 1}',
                      title: 'Day ${_days.length + 1}'))),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  label: const Text('Add another day'),
                ),
              ),

              // ---- 5. Save --------------------------------------------------
              SliverBox(
                top: 12,
                bottom: 40,
                child: GradientButton(
                  label: _isNew ? 'Create plan' : 'Save changes',
                  icon: Icons.save_rounded,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow(
      {required this.step, required this.onChanged, required this.onRemove});
  final WorkoutStep step;
  final ValueChanged<WorkoutStep> onChanged;
  final VoidCallback onRemove;

  WorkoutStep _copy({int? sets, int? reps, int? seconds}) => WorkoutStep(
        exercise: step.exercise,
        sets: sets ?? step.sets,
        reps: reps ?? step.reps,
        durationSeconds: seconds ?? step.durationSeconds,
        restSeconds: step.restSeconds,
      );

  Widget _stepper(
      BuildContext context, String label, int value, ValueChanged<int> set,
      {int min = 1, int max = 99, int by = 1}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: 'Decrease $label',
          onPressed: () => set((value - by).clamp(min, max).toInt()),
          icon: const Icon(Icons.remove_rounded, size: 18),
        ),
        Text('$value', style: Theme.of(context).textTheme.titleSmall),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: 'Increase $label',
          onPressed: () => set((value + by).clamp(min, max).toInt()),
          icon: const Icon(Icons.add_rounded, size: 18),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 8),
      decoration: BoxDecoration(
        color: context.palette.cardAlt,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(step.exercise.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall),
              ),
              IconButton(
                tooltip: 'Remove exercise',
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _stepper(
                  context, 'Sets', step.sets, (v) => onChanged(_copy(sets: v)),
                  max: 10),
              if (step.isTimed)
                _stepper(context, 'Sec', step.durationSeconds,
                    (v) => onChanged(_copy(seconds: v)),
                    min: 10, max: 300, by: 5)
              else
                _stepper(context, 'Reps', step.reps,
                    (v) => onChanged(_copy(reps: v)),
                    max: 50),
            ],
          ),
        ],
      ),
    );
  }
}
