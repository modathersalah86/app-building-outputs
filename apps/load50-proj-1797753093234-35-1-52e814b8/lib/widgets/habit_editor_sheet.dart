import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/habit_scope.dart';

const List<(String, String)> _emojiChoices = <(String, String)>[
  ('💧', 'Water'),
  ('📖', 'Read'),
  ('🏃', 'Run'),
  ('🧘', 'Meditate'),
  ('🥗', 'Eat well'),
  ('😴', 'Sleep'),
  ('✍️', 'Write'),
  ('🎯', 'Focus'),
];

Future<void> showHabitEditor(BuildContext context, {Habit? habit}) {
  final store = HabitScope.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => HabitEditorSheet(store: store, habit: habit),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, required this.store, this.habit});

  final HabitStore store;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _controller;
  late String _emoji;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? _emojiChoices.first.$1;
    _controller.addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    setState(() {});
  }

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    if (_isEditing) {
      widget.store.updateHabit(widget.habit!, name: name, emoji: _emoji);
    } else {
      widget.store.addHabit(name: name, emoji: _emoji);
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final insets = MediaQuery.viewInsetsOf(context);
    final canSave = _controller.text.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + insets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              _isEditing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              _isEditing
                  ? 'Update the name or icon for this habit.'
                  : 'Small steps, repeated daily, turn into progress.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              autofocus: !_isEditing,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) {
                if (canSave) {
                  _save();
                }
              },
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for five minutes',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pick an icon',
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final choice in _emojiChoices)
                  Semantics(
                    label: choice.$2,
                    selected: _emoji == choice.$1,
                    child: ChoiceChip(
                      label: Text(
                        choice.$1,
                        style: const TextStyle(fontSize: 20),
                      ),
                      selected: _emoji == choice.$1,
                      showCheckmark: false,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _emoji = choice.$1);
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: canSave ? _save : null,
                icon: const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Save changes' : 'Add habit'),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
