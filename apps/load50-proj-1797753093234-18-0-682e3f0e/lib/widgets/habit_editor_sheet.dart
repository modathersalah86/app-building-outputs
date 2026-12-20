import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';

const List<String> _emojis = <String>[
  '🎯',
  '💧',
  '📖',
  '🚶',
  '🧘',
  '🏃',
  '🥗',
  '😴',
  '💪',
  '✍️',
  '🧹',
  '🌿',
];

Future<void> showHabitEditor(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => HabitEditorSheet(habit: habit),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController = TextEditingController(
    text: widget.habit?.name ?? '',
  );
  late String _emoji = widget.habit?.emoji ?? _emojis.first;
  String? _error;

  bool get _isEditing => widget.habit != null;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _error = 'Give your habit a short name.';
      });
      return;
    }

    final store = HabitScope.of(context);
    final Habit? habit = widget.habit;
    if (habit != null) {
      store.updateHabit(habit, name: name, emoji: _emoji);
    } else {
      store.addHabit(name: name, emoji: _emoji);
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + keyboardInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              _isEditing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              _isEditing
                  ? 'Update the name or icon for this habit.'
                  : 'Small daily actions add up. Pick one to start.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onSubmitted: (_) => _save(),
              onChanged: (_) {
                if (_error != null) {
                  setState(() {
                    _error = null;
                  });
                }
              },
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Walk for 10 minutes',
                errorText: _error,
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            Text('Pick an icon', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String emoji in _emojis)
                  ChoiceChip(
                    label: Text(
                      emoji,
                      style: const TextStyle(fontSize: 20),
                    ),
                    selected: _emoji == emoji,
                    showCheckmark: false,
                    selectedColor: scheme.primaryContainer,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _emoji = emoji;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _save,
                    child: Text(_isEditing ? 'Save changes' : 'Add habit'),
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
