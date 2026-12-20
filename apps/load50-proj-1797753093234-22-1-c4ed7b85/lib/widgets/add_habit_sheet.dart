import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

const _emojiChoices = <String>[
  '🌱',
  '🧘',
  '📖',
  '💧',
  '🚶',
  '🏃',
  '🥗',
  '😴',
  '✍️',
  '🎸',
  '🧹',
  '☀️',
  '💪',
  '🧠',
  '🎯',
  '🚴',
];

class HabitDraft {
  const HabitDraft({required this.name, required this.emoji});

  final String name;
  final String emoji;
}

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) async {
  final draft = await showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 680),
    builder: (context) => _HabitEditorSheet(habit: habit),
  );
  if (draft == null) return;

  if (habit == null) {
    store.addHabit(name: draft.name, emoji: draft.emoji);
  } else {
    store.updateHabit(habit.id, name: draft.name, emoji: draft.emoji);
  }
  await HapticFeedback.mediumImpact();
}

class _HabitEditorSheet extends StatefulWidget {
  const _HabitEditorSheet({this.habit});

  final Habit? habit;

  @override
  State<_HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<_HabitEditorSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.habit?.name ?? '',
  );
  late String _emoji = widget.habit?.emoji ?? _emojiChoices.first;

  bool get _isEditing => widget.habit != null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(HabitDraft(name: name, emoji: _emoji));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isEditing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              _isEditing
                  ? 'Update the name or symbol for this daily habit.'
                  : 'Give your daily habit a short, clear name.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Practice guitar',
                prefixIcon: Icon(Icons.edit_rounded),
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text('Choose a symbol', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final emoji in _emojiChoices)
                  ChoiceChip(
                    label: Text(
                      emoji,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(fontSize: 20),
                    ),
                    selected: _emoji == emoji,
                    showCheckmark: false,
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _emoji = emoji);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 24),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (context, value, _) {
                final canSubmit = value.text.trim().isNotEmpty;
                return FilledButton.icon(
                  onPressed: canSubmit ? _submit : null,
                  icon: Icon(
                    _isEditing ? Icons.check_rounded : Icons.add_rounded,
                  ),
                  label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
