import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../state/workout_log.dart';
import '../utils/format.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/exercise_form_dialog.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.log,
    required this.exerciseId,
  });

  final WorkoutLog log;
  final String exerciseId;

  Future<void> _editExercise(BuildContext context, Exercise exercise) async {
    final draft = await showExerciseFormDialog(context, exercise: exercise);
    if (draft != null) {
      log.updateExercise(exercise.id, draft);
    }
  }

  Future<void> _deleteExercise(BuildContext context, Exercise exercise) async {
    final confirmed = await confirmDelete(context, exercise.name);
    if (!confirmed) {
      return;
    }
    log.removeExercise(exercise.id);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: log,
      builder: (context, _) {
        final exercise = log.findById(exerciseId);
        if (exercise == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Exercise')),
            body: const Center(
              child: Text('This exercise is no longer in the log.'),
            ),
          );
        }

        final weightLabel =
            exercise.weight > 0 ? ' • ${formatNumber(exercise.weight)} kg' : '';

        return Scaffold(
          appBar: AppBar(
            title: Text(exercise.name, overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                onPressed: () => _editExercise(context, exercise),
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit exercise',
              ),
              IconButton(
                onPressed: () => _deleteExercise(context, exercise),
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete exercise',
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              _DetailSummary(exercise: exercise),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text('Sets', style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  IconButton.filledTonal(
                    onPressed: exercise.sets > 1
                        ? () => log.removeSet(exercise.id)
                        : null,
                    icon: const Icon(Icons.remove),
                    tooltip: 'Remove set',
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: () => log.addSet(exercise.id),
                    icon: const Icon(Icons.add),
                    tooltip: 'Add set',
                  ),
                ],
              ),
              const SizedBox(height: 4),
              for (var index = 0; index < exercise.sets; index++)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: CheckboxListTile(
                    value: exercise.completedSets.contains(index),
                    onChanged: (_) => log.toggleSet(exercise.id, index),
                    title: Text('Set ${index + 1}'),
                    subtitle: Text('${exercise.reps} reps$weightLabel'),
                    secondary: CircleAvatar(child: Text('${index + 1}')),
                    controlAffinity: ListTileControlAffinity.trailing,
                  ),
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: exercise.completedCount == 0
                    ? null
                    : () => log.clearCompleted(exercise.id),
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset completed sets'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailSummary extends StatelessWidget {
  const _DetailSummary({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress =
        exercise.sets == 0 ? 0.0 : exercise.completedCount / exercise.sets;

    return Card(
      color: theme.colorScheme.surfaceContainerHigh,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Metric(value: '${exercise.sets}', label: 'Sets'),
                const SizedBox(width: 28),
                _Metric(value: '${exercise.reps}', label: 'Reps / set'),
                if (exercise.weight > 0) ...[
                  const SizedBox(width: 28),
                  _Metric(
                    value: formatNumber(exercise.weight),
                    label: 'Weight (kg)',
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: progress, minHeight: 8),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${exercise.completedCount} of ${exercise.sets} sets completed',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (exercise.weight > 0)
                  Text(
                    '${formatNumber(exercise.plannedVolume)} kg volume',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
