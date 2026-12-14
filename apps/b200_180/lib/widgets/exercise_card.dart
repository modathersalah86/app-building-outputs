import 'package:flutter/material.dart';

import '../models.dart';
import '../utils.dart';
import '../workout_scope.dart';
import '../workout_store.dart';
import 'number_stepper.dart';

const double _setColumnWidth = 34;
const double _doneColumnWidth = 44;

class ExerciseCard extends StatelessWidget {
  const ExerciseCard({super.key, required this.exercise});

  final Exercise exercise;

  Future<void> _confirmRemove(BuildContext context, WorkoutStore store) async {
    if (exercise.sets.isEmpty) {
      store.removeExercise(exercise.id);
      return;
    }
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Remove exercise?'),
        content: Text(
          'This removes ${exercise.name} and its ${exercise.sets.length} '
          '${plural(exercise.sets.length, 'set')} from this workout.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) store.removeExercise(exercise.id);
  }

  @override
  Widget build(BuildContext context) {
    final WorkoutStore store = WorkoutScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final int setCount = exercise.sets.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.fitness_center_rounded,
                    size: 20,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        exercise.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        exerciseSummary(exercise),
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove ${exercise.name}',
                  onPressed: () => _confirmRemove(context, store),
                  icon: const Icon(Icons.delete_outline_rounded),
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                children: <Widget>[
                  if (setCount == 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        'No sets yet. Add a set to start logging reps.',
                        textAlign: TextAlign.center,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else ...<Widget>[
                    _SetHeaderRow(text: text, scheme: scheme),
                    const SizedBox(height: 2),
                    for (int index = 0; index < setCount; index++)
                      _SetRow(exercise: exercise, index: index),
                  ],
                  const SizedBox(height: 2),
                  Row(
                    children: <Widget>[
                      TextButton.icon(
                        onPressed: () => store.addSet(exercise.id),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add set'),
                      ),
                      const Spacer(),
                      if (setCount > 0)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            '${exercise.completedSets}/$setCount done',
                            style: text.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetHeaderRow extends StatelessWidget {
  const _SetHeaderRow({required this.text, required this.scheme});

  final TextTheme text;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = text.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
    );
    return Row(
      children: <Widget>[
        SizedBox(
          width: _setColumnWidth,
          child: Center(child: Text('SET', style: style)),
        ),
        Expanded(child: Center(child: Text('REPS', style: style))),
        Expanded(child: Center(child: Text('WEIGHT', style: style))),
        SizedBox(
          width: _doneColumnWidth,
          child: Center(child: Text('DONE', style: style)),
        ),
      ],
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({required this.exercise, required this.index});

  final Exercise exercise;
  final int index;

  @override
  Widget build(BuildContext context) {
    final WorkoutStore store = WorkoutScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final ExerciseSet set = exercise.sets[index];
    final int number = index + 1;

    return Dismissible(
      key: ValueKey<String>('${exercise.id}-set-$number'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => store.removeSet(exercise.id, index),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 14),
        margin: const EdgeInsets.symmetric(vertical: 3),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Remove',
              style: text.labelMedium?.copyWith(
                color: scheme.onErrorContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: scheme.onErrorContainer,
            ),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: _setColumnWidth,
              child: Center(
                child: Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: set.completed
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$number',
                    style: text.labelMedium?.copyWith(
                      color: set.completed
                          ? scheme.onPrimary
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: NumberStepper(
                    compact: true,
                    value: '${set.reps}',
                    valueWidth: 26,
                    decreaseTooltip: 'Decrease reps, set $number',
                    increaseTooltip: 'Increase reps, set $number',
                    onDecrease: () => store.adjustReps(exercise.id, index, -1),
                    onIncrease: () => store.adjustReps(exercise.id, index, 1),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: NumberStepper(
                    compact: true,
                    value: formatWeight(set.weight),
                    valueWidth: 36,
                    decreaseTooltip: 'Decrease weight, set $number',
                    increaseTooltip: 'Increase weight, set $number',
                    onDecrease: () =>
                        store.adjustWeight(exercise.id, index, -2.5),
                    onIncrease: () =>
                        store.adjustWeight(exercise.id, index, 2.5),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: _doneColumnWidth,
              child: Center(
                child: IconButton(
                  tooltip: set.completed
                      ? 'Mark set $number as not done'
                      : 'Mark set $number as done',
                  onPressed: () => store.toggleSet(exercise.id, index),
                  icon: Icon(
                    set.completed
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked,
                    color: set.completed ? scheme.primary : scheme.outline,
                    size: 24,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 40,
                    height: 40,
                  ),
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
