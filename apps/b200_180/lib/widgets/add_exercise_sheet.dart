import 'package:flutter/material.dart';

import '../utils.dart';
import '../workout_scope.dart';
import '../workout_store.dart';
import 'number_stepper.dart';

Future<void> showAddExerciseSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (BuildContext sheetContext) => const AddExerciseSheet(),
  );
}

class AddExerciseSheet extends StatefulWidget {
  const AddExerciseSheet({super.key});

  @override
  State<AddExerciseSheet> createState() => _AddExerciseSheetState();
}

class _AddExerciseSheetState extends State<AddExerciseSheet> {
  final TextEditingController _nameController = TextEditingController();
  int _sets = 3;
  int _reps = 10;
  double _weight = 0;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _pick(String name) {
    setState(() {
      _nameController.text = name;
      _nameController.selection = TextSelection.collapsed(offset: name.length);
      _error = null;
    });
  }

  void _submit() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Give this exercise a name.');
      return;
    }
    final WorkoutStore store = WorkoutScope.of(context);
    store.addExercise(name: name, sets: _sets, reps: _reps, weight: _weight);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final String typed = _nameController.text.trim().toLowerCase();

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Add exercise',
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Pick a common lift or type your own, then choose the starting sets and reps.',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Exercise name',
                hintText: 'e.g. Bench Press',
                prefixIcon: const Icon(Icons.fitness_center_rounded),
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String name in kQuickExercises)
                  ChoiceChip(
                    label: Text(name),
                    selected: typed == name.toLowerCase(),
                    onSelected: (_) => _pick(name),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Expanded(
                  flex: 3,
                  child: _SheetStepper(
                    label: 'Sets',
                    value: '$_sets',
                    decreaseTooltip: 'Fewer starting sets',
                    increaseTooltip: 'More starting sets',
                    onDecrease: () => setState(() {
                      _sets = _sets > 1 ? _sets - 1 : 1;
                    }),
                    onIncrease: () => setState(() {
                      _sets = _sets < 10 ? _sets + 1 : 10;
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: _SheetStepper(
                    label: 'Reps',
                    value: '$_reps',
                    decreaseTooltip: 'Fewer starting reps',
                    increaseTooltip: 'More starting reps',
                    onDecrease: () => setState(() {
                      _reps = _reps > 1 ? _reps - 1 : 1;
                    }),
                    onIncrease: () => setState(() {
                      _reps = _reps < 100 ? _reps + 1 : 100;
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 4,
                  child: _SheetStepper(
                    label: 'Weight (kg)',
                    value: formatWeight(_weight),
                    decreaseTooltip: 'Lighter starting weight',
                    increaseTooltip: 'Heavier starting weight',
                    onDecrease: () => setState(() {
                      _weight = _weight - 2.5 < 0 ? 0 : _weight - 2.5;
                    }),
                    onIncrease: () => setState(() {
                      _weight = _weight + 2.5 > 500 ? 500 : _weight + 2.5;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey<String>('submit-exercise'),
                onPressed: _submit,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add exercise'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetStepper extends StatelessWidget {
  const _SheetStepper({
    required this.label,
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
    required this.decreaseTooltip,
    required this.increaseTooltip,
  });

  final String label;
  final String value;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final String decreaseTooltip;
  final String increaseTooltip;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        NumberStepper(
          value: value,
          onDecrease: onDecrease,
          onIncrease: onIncrease,
          decreaseTooltip: decreaseTooltip,
          increaseTooltip: increaseTooltip,
          expanded: true,
        ),
      ],
    );
  }
}
