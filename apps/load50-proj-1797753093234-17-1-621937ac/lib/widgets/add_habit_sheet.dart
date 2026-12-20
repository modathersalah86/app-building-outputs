import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

const List<String> _emojiChoices = [
  '💧',
  '📖',
  '🏃',
  '🧘',
  '🥗',
  '😴',
  '🧹',
  '✍️',
  '🎯',
  '🌿',
  '🎵',
  '☀️',
];

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: AddHabitSheet(store: store),
      );
    },
  );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, required this.store});

  final HabitStore store;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  String _emoji = '🎯';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    HapticFeedback.mediumImpact();
    widget.store.addHabit(name: name, emoji: _emoji);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canSubmit = _controller.text.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('New habit', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Pick one small action you can repeat every day.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _controller,
                    autofocus: true,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    maxLength: 40,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(
                      labelText: 'Habit name',
                      hintText: 'e.g. Drink a glass of water',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Choose an icon', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final emoji in _emojiChoices)
                        ChoiceChip(
                          label: Text(
                            emoji,
                            style: const TextStyle(fontSize: 22),
                          ),
                          selected: _emoji == emoji,
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _emoji = emoji);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: canSubmit ? _submit : null,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add habit'),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
