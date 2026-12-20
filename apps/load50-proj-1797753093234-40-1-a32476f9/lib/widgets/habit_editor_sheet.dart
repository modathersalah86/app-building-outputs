import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.emoji,
    required this.color,
  });

  final String name;
  final String emoji;
  final Color color;
}

Future<HabitDraft?> showHabitSheet(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => HabitEditorSheet(habit: habit),
  );
}

const List<String> _emojiChoices = [
  '💧',
  '📖',
  '🚶',
  '🧘',
  '🏃',
  '🌿',
  '🎯',
  '✍️',
  '💪',
  '🥗',
  '🎸',
  '🧹',
];

const List<_ColorChoice> _colorChoices = [
  _ColorChoice('Teal', Color(0xFF00696D)),
  _ColorChoice('Indigo', Color(0xFF4F5BD5)),
  _ColorChoice('Blue', Color(0xFF2F6FED)),
  _ColorChoice('Green', Color(0xFF2E7D32)),
  _ColorChoice('Amber', Color(0xFFB26A00)),
  _ColorChoice('Rose', Color(0xFFB5486B)),
];

class _ColorChoice {
  const _ColorChoice(this.label, this.value);

  final String label;
  final Color value;
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late String _emoji;
  late Color _color;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _nameController.addListener(_handleNameChanged);
    _emoji = habit?.emoji ?? _emojiChoices.first;
    _color = habit?.color ?? _colorChoices.first.value;
  }

  @override
  void dispose() {
    _nameController.removeListener(_handleNameChanged);
    _nameController.dispose();
    super.dispose();
  }

  void _handleNameChanged() => setState(() {});

  bool get _canSave => _nameController.text.trim().isNotEmpty;

  void _save() {
    if (!_canSave) {
      return;
    }
    Navigator.of(context).pop(
      HabitDraft(
        name: _nameController.text.trim(),
        emoji: _emoji,
        color: _color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isEditing = widget.habit != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        4,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
            const SizedBox(height: 6),
            Text(
              isEditing
                  ? 'Update the name, symbol, or accent color.'
                  : 'Small steps, repeated daily, become routines.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              autofocus: !isEditing,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 32,
              onSubmitted: (_) => _save(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for five minutes',
              ),
            ),
            const SizedBox(height: 12),
            Text('Pick a symbol', style: theme.textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final emoji in _emojiChoices)
                  ChoiceChip(
                    label: Text(emoji, style: const TextStyle(fontSize: 20)),
                    selected: _emoji == emoji,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _emoji = emoji),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Accent color', style: theme.textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final choice in _colorChoices)
                  Semantics(
                    button: true,
                    selected: _color == choice.value,
                    label: '${choice.label} accent',
                    child: InkWell(
                      onTap: () => setState(() => _color = choice.value),
                      customBorder: const CircleBorder(),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: choice.value,
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                          child: _color == choice.value
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 22,
                                  color: ThemeData.estimateBrightnessForColor(
                                            choice.value,
                                          ) ==
                                          Brightness.dark
                                      ? Colors.white
                                      : Colors.black87,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _canSave ? _save : null,
                child: Text(isEditing ? 'Save changes' : 'Add habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
