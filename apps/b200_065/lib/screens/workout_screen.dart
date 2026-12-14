import 'package:flutter/material.dart';

import '../models/workout_store.dart';
import '../widgets/add_exercise_sheet.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final WorkoutStore _store = WorkoutStore();

  Future<void> _addExercise() async {
    final result = await showModalBottomSheet<NewExercise>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AddExerciseSheet(),
    );
    if (result == null) return;
    _store.addExercise(
      name: result.name,
      setCount: result.sets,
      reps: result.reps,
      weight: result.weight,
    );
  }

  void _resetProgress() {
    _store.resetProgress();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Progress reset')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bound b200_065'),
        actions: [
          IconButton(
            onPressed: _resetProgress,
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Reset progress',
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: _SummaryCard(store: _store),
              ),
              Expanded(
                child: _store.exercises.isEmpty
                    ? _EmptyState(onAdd: _addExercise)
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: _store.exercises.length,
                        itemBuilder: (context, index) {
                          return _ExerciseCard(
                            exercise: _store.exercises[index],
                            index: index,
                            store: _store,
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addExercise,
        icon: const Icon(Icons.add),
        label: const Text('Add exercise'),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    label: 'Sets done',
                    value: '${store.completedSets}/${store.totalSets}',
                  ),
                ),
                Expanded(
                  child: _Stat(
                    label: 'Exercises',
                    value: '${store.exercises.length}',
                  ),
                ),
                Expanded(
                  child: _Stat(
                    label: 'Volume',
                    value: '${formatWeight(store.completedVolume)} kg',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: store.progress,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${(store.progress * 100).round()}% of today\u2019s sets complete',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.index,
    required this.store,
  });

  final Exercise exercise;
  final int index;
  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: exercise.isDone
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35)
          : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  child: Text('${index + 1}'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        exercise.summary,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Exercise options',
                  onSelected: (_) => store.removeExercise(exercise.id),
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'remove',
                      child: ListTile(
                        leading: Icon(Icons.delete_outline),
                        title: Text('Remove'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < exercise.sets.length; i++)
              _SetRow(
                number: i + 1,
                set: exercise.sets[i],
                onToggle: () => store.toggleSet(exercise.id, i),
              ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  const _SetRow({
    required this.number,
    required this.set,
    required this.onToggle,
  });

  final int number;
  final WorkoutSet set;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weightText =
        set.weight > 0 ? ' \u00b7 ${formatWeight(set.weight)} kg' : '';
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Row(
          children: [
            Checkbox(
              value: set.completed,
              onChanged: (_) => onToggle(),
              visualDensity: VisualDensity.compact,
            ),
            Expanded(
              child: Text(
                'Set $number \u2013 ${set.reps} reps$weightText',
                style: theme.textTheme.bodyMedium?.copyWith(
                  decoration: set.completed ? TextDecoration.lineThrough : null,
                  color: set.completed
                      ? theme.colorScheme.onSurfaceVariant
                      : null,
                ),
              ),
            ),
            Icon(
              set.completed
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              size: 18,
              color: set.completed
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fitness_center,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('No exercises yet', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Add an exercise to start logging your sets and reps.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add exercise'),
            ),
          ],
        ),
      ),
    );
  }
}
