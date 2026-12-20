import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

const List<String> habitEmojis = <String>[
  '💧',
  '📖',
  '🚶',
  '🧘',
  '🏋️',
  '🥗',
  '😴',
  '✍️',
  '🎸',
  '🧹',
  '☀️',
  '💊',
];

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  final scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: scheme.surfaceContainerLow,
    builder: (sheetContext) {
      final keyboardInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          snap: true,
          snapSizes: const <double>[0.72, 0.95],
          builder: (context, scrollController) {
            return _AddHabitSheet(
              store: store,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet({required this.store, required this.scrollController});

  final HabitStore store;
  final ScrollController scrollController;

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final TextEditingController _nameController = TextEditingController();
  int _selectedEmoji = 0;

  bool get _canSubmit => _nameController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    widget.store.addHabit(name: name, emoji: habitEmojis[_selectedEmoji]);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      children: <Widget>[
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            children: <Widget>[
              Text(
                'New habit',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pick a small action you can repeat every day, then give it a name.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _nameController,
                autofocus: true,
                maxLength: 40,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Drink water',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Choose an icon',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (var index = 0; index < habitEmojis.length; index++)
                    ChoiceChip(
                      label: Text(
                        habitEmojis[index],
                        style: const TextStyle(fontSize: 22, height: 1.2),
                      ),
                      selected: _selectedEmoji == index,
                      showCheckmark: false,
                      tooltip: 'Icon ${index + 1} of ${habitEmojis.length}',
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedEmoji = index);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(
              top: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: FilledButton.icon(
              onPressed: _canSubmit ? _submit : null,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Add habit'),
            ),
          ),
        ),
      ],
    );
  }
}
