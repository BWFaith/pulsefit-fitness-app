import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/scroll_reveal.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/sliver_helpers.dart';
import '../../data/models/enums.dart';
import '../../data/models/nutrition_models.dart';
import '../../providers/nutrition_provider.dart';

class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  void _addMeal(BuildContext context, WidgetRef ref, MealType type) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (c) => _AddMealSheet(
        initialType: type,
        onSave: (m) {
          ref.read(nutritionProvider.notifier).addMeal(m);
          Navigator.pop(c);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(nutritionProvider);
    final goal = ref.watch(calorieGoalProvider);
    final theme = Theme.of(context);
    final p = context.palette;
    final remaining = goal - n.calories;
    final over = remaining < 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ---- 1. Header ----------------------------------------------------
          SliverBox(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Expanded(
                        child: Text('Nutrition',
                            style: theme.textTheme.displaySmall)),
                    IconButton.filledTonal(
                      tooltip: 'Add meal',
                      onPressed: () => _addMeal(context, ref, MealType.snack),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---- 2. Calories ring + macros -----------------------------------
          SliverBox(
            top: 20,
            child: ScrollReveal(
              child: AppCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        ProgressRing(
                          value: n.calories / goal,
                          size: 138,
                          stroke: 14,
                          gradient: over
                              ? const LinearGradient(
                                  colors: [AppColors.danger, AppColors.rose])
                              : AppColors.brandGradient,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(Fmt.number(n.calories),
                                  style: theme.textTheme.headlineMedium),
                              Text('kcal', style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(over ? 'Over by' : 'Remaining',
                                  style: theme.textTheme.bodySmall),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                    '${Fmt.number(remaining.abs())} kcal',
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                            color: over
                                                ? AppColors.danger
                                                : p.accentText)),
                              ),
                              const SizedBox(height: 6),
                              Text('Goal ${Fmt.number(goal)} kcal',
                                  style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        _Macro('Protein', n.protein, 140, AppColors.rose),
                        _Macro('Carbs', n.carbs, 260, AppColors.amber),
                        _Macro('Fat', n.fat, 70, AppColors.water),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---- 3. Water -----------------------------------------------------
          const SliverBox(
            child:
                SectionHeader(title: 'Water', subtitle: 'Tap to log a drink'),
          ),
          SliverBox(
            child: ScrollReveal(
              child: AppCard(
                child: Row(
                  children: [
                    _WaterGlass(progress: n.waterProgress),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('${Fmt.number(n.waterMl)} ml',
                                style: theme.textTheme.headlineMedium),
                          ),
                          Text('of ${Fmt.number(n.waterGoalMl)} ml goal',
                              style: theme.textTheme.bodySmall),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final ml in const [150.0, 250.0, 500.0])
                                ActionChip(
                                  label: Text('+${ml.round()}'),
                                  avatar: const Icon(Icons.water_drop_rounded,
                                      size: 16, color: AppColors.water),
                                  onPressed: () => ref
                                      .read(nutritionProvider.notifier)
                                      .addWater(ml),
                                ),
                              ActionChip(
                                label: const Text('Undo'),
                                avatar:
                                    const Icon(Icons.undo_rounded, size: 16),
                                onPressed: () => ref
                                    .read(nutritionProvider.notifier)
                                    .undoWater(250),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---- 4. Meals by type --------------------------------------------
          const SliverBox(child: SectionHeader(title: "Today's meals")),
          SliverResponsive(
            sliver: SliverList.separated(
              itemCount: MealType.values.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final type = MealType.values[i];
                final meals = n.byType(type);
                final total = meals.fold(0, (a, m) => a + m.calories);
                return StaggeredReveal(
                  index: i,
                  child: AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(type.icon, color: p.accentText),
                            const SizedBox(width: 10),
                            Expanded(
                                child: Text(type.label,
                                    style: theme.textTheme.titleMedium)),
                            Text('$total kcal',
                                style: theme.textTheme.bodySmall),
                            IconButton(
                              tooltip: 'Add ${type.label.toLowerCase()}',
                              onPressed: () => _addMeal(context, ref, type),
                              icon:
                                  const Icon(Icons.add_circle_outline_rounded),
                            ),
                          ],
                        ),
                        if (meals.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text('Nothing logged yet.',
                                style: theme.textTheme.bodySmall),
                          ),
                        for (final m in meals)
                          Dismissible(
                            key: ValueKey(m.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => ref
                                .read(nutritionProvider.notifier)
                                .removeMeal(m.id),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 16),
                              color: AppColors.danger.withValues(alpha: 0.2),
                              child: const Icon(Icons.delete_rounded,
                                  color: AppColors.danger),
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(m.name,
                                  style: theme.textTheme.titleSmall),
                              subtitle: Text(
                                  'P ${m.protein}g - C ${m.carbs}g - F ${m.fat}g',
                                  style: theme.textTheme.bodySmall),
                              trailing: Text('${m.calories} kcal',
                                  style: theme.textTheme.titleSmall),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ---- 5. AI nudge --------------------------------------------------
          SliverBox(
            top: 20,
            bottom: 40,
            child: ScrollReveal(
              child: AppCard(
                gradient: AppColors.greenGradient,
                child: Row(
                  children: [
                    const Icon(Icons.eco_rounded,
                        color: Colors.white, size: 32),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        over
                            ? 'You are over your goal today. A walk and a lighter dinner will balance it out.'
                            : 'Aim for protein at every meal to support recovery and fullness.',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Macro extends StatelessWidget {
  const _Macro(this.label, this.value, this.target, this.color);
  final String label;
  final int value;
  final int target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.bodySmall),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: (value / target).clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 900),
                builder: (c, v, _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 8,
                  color: color,
                  backgroundColor: context.palette.cardAlt,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text('${value}g', style: theme.textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}

class _WaterGlass extends StatelessWidget {
  const _WaterGlass({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: 'Water ${(progress * 100).round()} percent of goal',
      child: Container(
        width: 84,
        height: 130,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
            bottomLeft: Radius.circular(26),
            bottomRight: Radius.circular(26),
          ),
          border: Border.all(color: p.border, width: 3),
          color: p.cardAlt,
        ),
        clipBehavior: Clip.antiAlias,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: progress),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (c, v, _) => Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: v.clamp(0.02, 1.0),
              widthFactor: 1,
              child: const DecoratedBox(
                decoration: BoxDecoration(gradient: AppColors.coolGradient),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddMealSheet extends StatefulWidget {
  const _AddMealSheet({required this.initialType, required this.onSave});
  final MealType initialType;
  final ValueChanged<MealEntry> onSave;

  @override
  State<_AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends State<_AddMealSheet> {
  final _name = TextEditingController();
  final _kcal = TextEditingController();
  final _protein = TextEditingController();
  final _carbs = TextEditingController();
  final _fat = TextEditingController();
  late MealType _type = widget.initialType;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _kcal, _protein, _carbs, _fat]) {
      c.dispose();
    }
    super.dispose();
  }

  int _n(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  void _save() {
    if (_name.text.trim().isEmpty || _n(_kcal) <= 0) {
      setState(() => _error = 'Add a name and calories greater than 0.');
      return;
    }
    widget.onSave(MealEntry(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      name: _name.text.trim(),
      type: _type,
      calories: _n(_kcal),
      protein: _n(_protein),
      carbs: _n(_carbs),
      fat: _n(_fat),
    ));
  }

  Widget _num(String label, TextEditingController c) => Expanded(
        child: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: label),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          24, 4, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add food', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Food name'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final t in MealType.values)
                ChoiceChip(
                  label: Text(t.label),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(children: [_num('Calories (kcal)', _kcal)]),
          const SizedBox(height: 12),
          Row(
            children: [
              _num('Protein g', _protein),
              const SizedBox(width: 10),
              _num('Carbs g', _carbs),
              const SizedBox(width: 10),
              _num('Fat g', _fat),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_error!,
                  style: const TextStyle(color: AppColors.danger)),
            ),
          const SizedBox(height: 18),
          GradientButton(
              label: 'Add to today', icon: Icons.add_rounded, onPressed: _save),
        ],
      ),
    );
  }
}
