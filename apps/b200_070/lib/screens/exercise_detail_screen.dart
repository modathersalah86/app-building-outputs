import 'package:flutter/material.dart';

import '../formatting.dart';
import '../models.dart';
import '../workout_log.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.log,
    required this.exerciseId,
  });

  final WorkoutLog log;
  final String exerciseId;

  Future<void> _addSet(BuildContext context) async {
    final set = await showDialog<WorkoutSet>(
      context: context,
      builder: (_) => const _AddSetDialog(),
    );
    if (set != null) log.addSet(exerciseId, set);
  }

  void _deleteExercise(BuildContext context) {
    log.removeExercise(exerciseId);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: log,
      builder: (context, _) {
        final exercise = log.findExercise(exerciseId);
        if (exercise == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Exercise')),
            body: const Center(child: Text('This exercise was removed.')),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(exercise.name),
            actions: [
              IconButton(
                tooltip: 'Remove exercise',
                onPressed: () => _deleteExercise(context),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addSet(context),
            icon: const Icon(Icons.add),
            label: const Text('Set'),
          ),
          body: exercise.sets.isEmpty
              ? _EmptySets(onAdd: () => _addSet(context))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                  children: [
                    _SetSummary(exercise: exercise),
                    const SizedBox(height: 16),
                    for (var i = 0; i < exercise.sets.length; i++)
                      _SetCard(
                        index: i,
                        set: exercise.sets[i],
                        onDelete: () => log.removeSet(exerciseId, i),
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _SetSummary extends StatelessWidget {
  const _SetSummary({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final volume = exercise.isBodyweight
        ? '${exercise.totalReps} reps'
        : '${formatKg(exercise.totalVolume)} kg';
    final setWord = exercise.sets.length == 1 ? 'set' : 'sets';
    return Card(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.fitness_center, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${exercise.sets.length} $setWord • ${exercise.totalReps} reps',
                    style: textTheme.titleMedium?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Total $volume',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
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

class _SetCard extends StatelessWidget {
  const _SetCard({
    required this.index,
    required this.set,
    required this.onDelete,
  });

  final int index;
  final WorkoutSet set;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: Text('${index + 1}'),
        ),
        title: Text('${set.reps} reps'),
        subtitle: Text(
          set.weightKg == 0 ? 'Bodyweight' : '${formatKg(set.weightKg)} kg',
        ),
        trailing: IconButton(
          tooltip: 'Remove set',
          onPressed: onDelete,
          icon: const Icon(Icons.remove_circle_outline),
        ),
      ),
    );
  }
}

class _EmptySets extends StatelessWidget {
  const _EmptySets({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('📋', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text(
              'No sets logged',
              style: textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Add a set to record reps and the weight you used.',
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add set'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddSetDialog extends StatefulWidget {
  const _AddSetDialog();

  @override
  State<_AddSetDialog> createState() => _AddSetDialogState();
}

class _AddSetDialogState extends State<_AddSetDialog> {
  final TextEditingController _reps = TextEditingController();
  final TextEditingController _weight = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reps.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _submit() {
    final reps = int.tryParse(_reps.text.trim());
    final weight = double.tryParse(_weight.text.trim()) ?? 0;
    if (reps == null || reps <= 0) {
      setState(() => _error = 'Enter a positive number of reps.');
      return;
    }
    if (weight < 0) {
      setState(() => _error = 'Weight cannot be negative.');
      return;
    }
    Navigator.of(context).pop(WorkoutSet(reps: reps, weightKg: weight));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add set'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _reps,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Reps',
              hintText: 'e.g. 8',
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _weight,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Weight (kg, optional)',
              hintText: 'e.g. 60',
            ),
            onSubmitted: (_) => _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
