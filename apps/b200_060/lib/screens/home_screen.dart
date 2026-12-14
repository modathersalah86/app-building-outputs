import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../state/workout_log.dart';
import '../utils/format.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/exercise_form_dialog.dart';
import 'exercise_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.log});

  final WorkoutLog log;

  Future<void> _addExercise(BuildContext context) async {
    final draft = await showExerciseFormDialog(context);
    if (draft != null) {
      log.addExercise(draft);
    }
  }

  Future<void> _deleteExercise(BuildContext context, Exercise exercise) async {
    final confirmed = await confirmDelete(context, exercise.name);
    if (!confirmed) {
      return;
    }
    log.removeExercise(exercise.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${exercise.name} removed from today\'s log.')),
      );
    }
  }

  void _openDetail(BuildContext context, Exercise exercise) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExerciseDetailScreen(
          log: log,
          exerciseId: exercise.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workout Log')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addExercise(context),
        icon: const Icon(Icons.add),
        label: const Text('Log exercise'),
      ),
      body: ListenableBuilder(
        listenable: log,
        builder: (context, _) {
          final exercises = log.exercises;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              _SessionSummary(log: log),
              const SizedBox(height: 16),
              if (exercises.isEmpty)
                const _EmptyState()
              else
                ...exercises.map(
                  (exercise) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ExerciseCard(
                      exercise: exercise,
                      onTap: () => _openDetail(context, exercise),
                      onDelete: () => _deleteExercise(context, exercise),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SessionSummary extends StatelessWidget {
  const _SessionSummary({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalSets = log.totalSets;
    final progress = totalSets == 0 ? 0.0 : log.completedSets / totalSets;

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
                Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(_today(), style: theme.textTheme.titleSmall),
                ),
                Text(
                  '${log.completedSets}/$totalSets sets',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: progress, minHeight: 8),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _SummaryStat(
                  value: '${log.exerciseCount}',
                  label: 'Exercises',
                ),
                _SummaryStat(value: '${log.totalReps}', label: 'Reps planned'),
                _SummaryStat(
                  value: formatNumber(log.totalVolume),
                  label: 'Volume (kg)',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _today() {
    const weekdays = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final now = DateTime.now();
    return '${weekdays[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.fitness_center, size: 56, color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text('No exercises yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Tap "Log exercise" to record your sets and reps.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onTap,
    required this.onDelete,
  });

  final Exercise exercise;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress =
        exercise.sets == 0 ? 0.0 : exercise.completedCount / exercise.sets;
    final weightLabel =
        exercise.weight > 0 ? ' • ${formatNumber(exercise.weight)} kg' : '';

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: exercise.isComplete
                    ? theme.colorScheme.primary
                    : theme.colorScheme.secondaryContainer,
                foregroundColor: exercise.isComplete
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSecondaryContainer,
                child: Icon(
                  exercise.isComplete ? Icons.check : Icons.fitness_center,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${exercise.sets} sets × ${exercise.reps} reps$weightLabel',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${exercise.completedCount}/${exercise.sets}',
                style: theme.textTheme.labelMedium,
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete ${exercise.name}',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
