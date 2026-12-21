import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitDraft {
  const HabitDraft(this.name, this.emoji);

  final String name;
  final String emoji;
}

const List<String> _emojiChoices = <String>[
  '💧',
  '🚶',
  '📖',
  '🌙',
  '🧘',
  '🏃',
  '🥗',
  '✍️',
  '🎧',
  '🌿',
  '☀️',
  '💤',
  '🧹',
  '🎸',
];

Future<HabitDraft?> showHabitEditor(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (BuildContext context) {
      return HabitEditorSheet(habit: habit);
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _controller;
  late String _emoji;
  String? _error;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? _emojiChoices.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() {
        _error = 'Give this habit a short name.';
      });
      return;
    }
    Navigator.of(context).pop(HabitDraft(name, _emoji));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              _isEditing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Small, repeatable actions work best.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for 5 minutes',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 20),
            Text('Pick an icon', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _emojiChoices.map((String emoji) {
                final bool selected = emoji == _emoji;
                return ChoiceChip(
                  label: Text(emoji, style: const TextStyle(fontSize: 22)),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() {
                      _emoji = emoji;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: Icon(_isEditing ? Icons.check : Icons.add),
              label: Text(_isEditing ? 'Save changes' : 'Add habit'),
            ),
          ],
        ),
      ),
    );
  }
}
