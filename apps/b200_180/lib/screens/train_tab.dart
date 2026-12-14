import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets/add_exercise_sheet.dart';
import '../widgets/exercise_card.dart';
import '../widgets/session_summary_card.dart';
import '../workout_scope.dart';
import '../workout_store.dart';

class TrainTab extends StatelessWidget {
  const TrainTab({super.key, required this.onWorkoutFinished});

  final VoidCallback onWorkoutFinished;

  Future<void> _renameWorkout(BuildContext context) async {
    final WorkoutStore store = WorkoutScope.of(context);
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) =>
          _RenameWorkoutDialog(initialName: store.current.name),
    );
    if (name != null) store.renameCurrent(name);
  }

  @override
  Widget build(BuildContext context) {
    final WorkoutStore store = WorkoutScope.of(context);
    final Workout workout = store.current;
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final bool hasExercises = workout.exercises.isNotEmpty;
    final bool canFinish =
        workout.exercises.any((exercise) => exercise.sets.isNotEmpty);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        SessionSummaryCard(
          workout: workout,
          onEditName: () => _renameWorkout(context),
        ),
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            Text(
              'Exercises',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 8),
            if (hasExercises)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${workout.exerciseCount}',
                  style: text.labelMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            const Spacer(),
            if (hasExercises)
              TextButton.icon(
                onPressed: () => showAddExerciseSheet(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add exercise'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (!hasExercises)
          _EmptyExercises(onAdd: () => showAddExerciseSheet(context))
        else
          for (final Exercise exercise in workout.exercises)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ExerciseCard(exercise: exercise),
            ),
        const SizedBox(height: 8),
        if (hasExercises && !canFinish)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Add at least one set to finish this workout.',
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        FilledButton.icon(
          onPressed: canFinish
              ? () {
                  if (store.finishWorkout()) onWorkoutFinished();
                }
              : null,
          icon: const Icon(Icons.flag_rounded),
          label: const Text('Finish workout'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            textStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _EmptyExercises extends StatelessWidget {
  const _EmptyExercises({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.fitness_center_rounded,
              size: 30,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No exercises yet',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Add your first exercise to start logging sets and reps for this session.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          FilledButton.tonalIcon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add exercise'),
          ),
        ],
      ),
    );
  }
}

class _RenameWorkoutDialog extends StatefulWidget {
  const _RenameWorkoutDialog({required this.initialName});

  final String initialName;

  @override
  State<_RenameWorkoutDialog> createState() => _RenameWorkoutDialogState();
}

class _RenameWorkoutDialogState extends State<_RenameWorkoutDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialName);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter a name for this workout.');
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rename workout'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        onChanged: (_) => setState(() => _error = null),
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: 'Workout name',
          hintText: 'e.g. Push day',
          errorText: _error,
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
