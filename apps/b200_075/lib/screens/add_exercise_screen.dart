import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/workout.dart';

class AddExerciseScreen extends StatefulWidget {
  const AddExerciseScreen({super.key});

  @override
  State<AddExerciseScreen> createState() => _AddExerciseScreenState();
}

class _SetInput {
  _SetInput()
      : weightController = TextEditingController(),
        repsController = TextEditingController();

  final TextEditingController weightController;
  final TextEditingController repsController;

  void dispose() {
    weightController.dispose();
    repsController.dispose();
  }
}

class _AddExerciseScreenState extends State<AddExerciseScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final List<_SetInput> _sets = <_SetInput>[_SetInput()];

  @override
  void dispose() {
    _nameController.dispose();
    for (final _SetInput set in _sets) {
      set.dispose();
    }
    super.dispose();
  }

  void _addSet() {
    setState(() => _sets.add(_SetInput()));
  }

  void _removeSet(int index) {
    if (_sets.length == 1) {
      return;
    }
    setState(() {
      _sets[index].dispose();
      _sets.removeAt(index);
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final String name = _nameController.text.trim();
    final List<WorkoutSet> sets = _sets.map((_SetInput input) {
      return WorkoutSet(
        weight: double.parse(input.weightController.text.trim()),
        reps: int.parse(input.repsController.text.trim()),
      );
    }).toList();
    Navigator.of(context).pop(Exercise(name: name, sets: sets));
  }

  String? _validateWeight(String? value) {
    final double? parsed = double.tryParse((value ?? '').trim());
    if (parsed == null) {
      return 'Required';
    }
    if (parsed < 0) {
      return 'Invalid';
    }
    return null;
  }

  String? _validateReps(String? value) {
    final int? parsed = int.tryParse((value ?? '').trim());
    if (parsed == null) {
      return 'Required';
    }
    if (parsed <= 0) {
      return 'Invalid';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('New exercise'),
        actions: <Widget>[
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: <Widget>[
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Exercise name',
                hintText: 'e.g. Bench press',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.fitness_center),
              ),
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a name';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Row(
              children: <Widget>[
                Text('Sets', style: theme.textTheme.titleMedium),
                const Spacer(),
                Text(
                  '${_sets.length}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < _sets.length; i++) _buildSetRow(i, theme),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: _addSet,
              icon: const Icon(Icons.add),
              label: const Text('Add set'),
            ),
            const SizedBox(height: 24),
            Text(
              'Tip: tap a set chip on the home screen to mark it complete. '
              'Volume is weight × reps.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSetRow(int index, ThemeData theme) {
    final _SetInput input = _sets[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 16, right: 8),
            child: CircleAvatar(
              radius: 14,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              child: Text(
                '${index + 1}',
                style: theme.textTheme.labelMedium,
              ),
            ),
          ),
          Expanded(
            child: TextFormField(
              controller: input.weightController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              validator: _validateWeight,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              controller: input.repsController,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: const InputDecoration(
                labelText: 'Reps',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              validator: _validateReps,
            ),
          ),
          IconButton(
            tooltip: 'Remove set',
            onPressed: _sets.length == 1 ? null : () => _removeSet(index),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}
