import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

const List<String> habitEmojis = [
  '💧',
  '📖',
  '🏃',
  '🧘',
  '🥗',
  '🛌',
  '✍️',
  '🎯',
  '🎸',
  '🧹',
  '🌿',
  '☀️',
];

class HabitDraft {
  const HabitDraft({required this.name, required this.emoji});

  final String name;
  final String emoji;
}

Future<HabitDraft?> showHabitEditor(
  BuildContext context, {
  Habit? initial,
}) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (context) => HabitEditorSheet(initial: initial),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.initial});

  final Habit? initial;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _controller;
  late String _emoji;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial?.name ?? '');
    _emoji = widget.initial?.emoji ?? habitEmojis.first;
    _controller.addListener(_handleTextChanged);
  }

  void _handleTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    _controller.dispose();
    super.dispose();
  }

  bool get _canSave => _controller.text.trim().isNotEmpty;

  void _save() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(HabitDraft(name: name, emoji: _emoji));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isEditing = widget.initial != null;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEditing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isEditing
                  ? 'Update the name or symbol for this routine.'
                  : 'Keep it small enough to do on a busy day.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _controller,
              autofocus: true,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) {
                if (_canSave) _save();
              },
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Walk for 10 minutes',
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Symbol',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final emoji in habitEmojis)
                  ChoiceChip(
                    label: Text(
                      emoji,
                      style: const TextStyle(fontSize: 22),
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
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _canSave ? _save : null,
                icon: Icon(
                  isEditing ? Icons.check_rounded : Icons.add_rounded,
                ),
                label: Text(isEditing ? 'Save changes' : 'Add habit'),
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
