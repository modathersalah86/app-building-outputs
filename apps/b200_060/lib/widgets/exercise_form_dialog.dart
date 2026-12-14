import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/exercise.dart';
import '../utils/format.dart';

Future<ExerciseDraft?> showExerciseFormDialog(
  BuildContext context, {
  Exercise? exercise,
}) {
  return showDialog<ExerciseDraft>(
    context: context,
    builder: (_) => _ExerciseFormDialog(exercise: exercise),
  );
}

class _ExerciseFormDialog extends StatefulWidget {
  const _ExerciseFormDialog({this.exercise});

  final Exercise? exercise;

  @override
  State<_ExerciseFormDialog> createState() => _ExerciseFormDialogState();
}

class _ExerciseFormDialogState extends State<_ExerciseFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _weightController;
  late int _sets;
  late int _reps;

  @override
  void initState() {
    super.initState();
    final exercise = widget.exercise;
    _nameController = TextEditingController(text: exercise?.name ?? '');
    _weightController = TextEditingController(
      text: exercise == null || exercise.weight == 0
          ? ''
          : formatNumber(exercise.weight),
    );
    _sets = exercise?.sets ?? 3;
    _reps = exercise?.reps ?? 10;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final weight = double.tryParse(_weightController.text.trim()) ?? 0;
    Navigator.of(context).pop(
      ExerciseDraft(
        name: _nameController.text.trim(),
        sets: _sets,
        reps: _reps,
        weight: weight.clamp(0, 999).toDouble(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.exercise != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit exercise' : 'Log exercise'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Exercise',
                  hintText: 'Bench press',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter an exercise name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _CounterField(
                label: 'Sets',
                value: _sets,
                min: 1,
                max: 20,
                onChanged: (value) => setState(() => _sets = value),
              ),
              const SizedBox(height: 8),
              _CounterField(
                label: 'Reps per set',
                value: _reps,
                min: 1,
                max: 100,
                onChanged: (value) => setState(() => _reps = value),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _weightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Weight per set (optional)',
                  suffixText: 'kg',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) {
                    return null;
                  }
                  final parsed = double.tryParse(text);
                  if (parsed == null || parsed < 0 || parsed > 999) {
                    return 'Use a weight between 0 and 999';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}

class _CounterField extends StatelessWidget {
  const _CounterField({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
        IconButton.filledTonal(
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
          tooltip: 'Decrease $label',
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ),
        IconButton.filledTonal(
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add),
          tooltip: 'Increase $label',
        ),
      ],
    );
  }
}
