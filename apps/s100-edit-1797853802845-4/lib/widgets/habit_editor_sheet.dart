import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

Future<void> showHabitEditor(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (BuildContext context) {
      return HabitEditorSheet(store: store, habit: habit);
    },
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
  static const List<_IconChoice> _iconChoices = <_IconChoice>[
    _IconChoice('🌿', 'Calm'),
    _IconChoice('💧', 'Water'),
    _IconChoice('🚶', 'Walk'),
    _IconChoice('📖', 'Read'),
    _IconChoice('🧘', 'Meditate'),
    _IconChoice('🌙', 'Wind down'),
    _IconChoice('🥗', 'Eat well'),
    _IconChoice('✍️', 'Journal'),
    _IconChoice('🎧', 'Music'),
    _IconChoice('💪', 'Move'),
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller = TextEditingController(
    text: widget.habit?.name ?? '',
  );
  late String _selectedEmoji = widget.habit?.emoji ?? _iconChoices.first.emoji;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final String name = _controller.text.trim();
    if (widget.habit == null) {
      widget.store.addHabit(name: name, emoji: _selectedEmoji);
    } else {
      widget.store.updateHabit(
        widget.habit!.id,
        name: name,
        emoji: _selectedEmoji,
      );
    }
    HapticFeedback.lightImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isEditing = widget.habit != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                isEditing ? 'Edit habit' : 'New habit',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Choose one small action you can repeat every day.',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _controller,
                autofocus: !isEditing,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                maxLength: 40,
                onFieldSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Evening walk',
                  prefixIcon: const Icon(Icons.edit_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: (String? value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Give this habit a short name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Text(
                'Icon',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _iconChoices.map((_IconChoice choice) {
                  final bool selected = _selectedEmoji == choice.emoji;
                  return Semantics(
                    label: choice.label,
                    selected: selected,
                    child: ChoiceChip(
                      label: Text(
                        choice.emoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) {
                        setState(() => _selectedEmoji = choice.emoji);
                      },
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(isEditing ? 'Save changes' : 'Add habit'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconChoice {
  const _IconChoice(this.emoji, this.label);

  final String emoji;
  final String label;
}
