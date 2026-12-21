import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

const List<String> habitEmojis = <String>[
  '💧',
  '🚶',
  '📖',
  '🧘',
  '🌿',
  '☀️',
  '🏋️',
  '✍️',
  '🥗',
  '😴',
];

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        snap: true,
        snapSizes: const <double>[0.78, 0.95],
        builder: (BuildContext context, ScrollController scrollController) {
          return _AddHabitForm(
            store: store,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class _AddHabitForm extends StatefulWidget {
  const _AddHabitForm({
    required this.store,
    required this.scrollController,
  });

  final HabitStore store;
  final ScrollController scrollController;

  @override
  State<_AddHabitForm> createState() => _AddHabitFormState();
}

class _AddHabitFormState extends State<_AddHabitForm> {
  final TextEditingController _titleController = TextEditingController();
  String _emoji = habitEmojis.first;
  bool _showError = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _submit() {
    final String title = _titleController.text.trim();
    if (title.isEmpty) {
      setState(() => _showError = true);
      HapticFeedback.heavyImpact();
      return;
    }
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    widget.store.addHabit(title: title, emoji: _emoji);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Habit added')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(24, 4, 24, 24 + bottomInset),
      children: [
        Text(
          'New habit',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Small steps, repeated daily.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _titleController,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          maxLength: 60,
          onChanged: (_) {
            if (_showError) setState(() => _showError = false);
          },
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Stretch for 5 minutes',
            errorText: _showError ? 'Give your habit a name' : null,
            counterText: '',
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Choose an icon',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final String emoji in habitEmojis)
              ChoiceChip(
                label: Text(
                  emoji,
                  style: const TextStyle(fontSize: 22),
                  textScaler: TextScaler.noScaling,
                ),
                selected: _emoji == emoji,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  setState(() => _emoji = emoji);
                },
                showCheckmark: false,
                selectedColor: scheme.secondaryContainer,
                backgroundColor: scheme.surfaceContainerHighest,
                side: BorderSide(
                  color: _emoji == emoji ? scheme.primary : Colors.transparent,
                  width: 2,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
              ),
          ],
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Add habit'),
          ),
        ),
      ],
    );
  }
}
