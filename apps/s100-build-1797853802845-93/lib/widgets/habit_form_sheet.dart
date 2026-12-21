import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme.dart';
import 'emoji_avatar.dart';

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.emoji,
    required this.colorIndex,
  });

  final String name;
  final String emoji;
  final int colorIndex;
}

const List<String> _emojiChoices = <String>[
  '💧',
  '🚶',
  '📖',
  '🧘',
  '🏃',
  '🥗',
  '😴',
  '✍️',
  '🎯',
  '☀️',
  '💪',
  '🎧',
];

Future<HabitDraft?> showHabitSheet(
  BuildContext context, {
  Habit? habit,
}) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext context) => _HabitFormSheet(habit: habit),
  );
}

class _HabitFormSheet extends StatefulWidget {
  const _HabitFormSheet({this.habit});

  final Habit? habit;

  @override
  State<_HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<_HabitFormSheet> {
  late final TextEditingController _nameController;
  late String _emoji;
  late int _colorIndex;
  String? _error;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? _emojiChoices.first;
    _colorIndex = widget.habit?.colorIndex ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _error = 'Give your habit a short name first.';
      });
      return;
    }
    HapticFeedback.lightImpact();
    Navigator.of(context).pop(
      HabitDraft(name: name, emoji: _emoji, colorIndex: _colorIndex),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboard),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                EmojiAvatar(
                  emoji: _emoji,
                  colorIndex: _colorIndex,
                  size: 56,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _isEditing ? 'Edit habit' : 'New habit',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Keep it small and repeatable.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              autofocus: !_isEditing,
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
                hintText: 'e.g. Drink a glass of water',
                errorText: _error,
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Symbol',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String emoji in _emojiChoices)
                  ChoiceChip(
                    label: Text(emoji, style: const TextStyle(fontSize: 20)),
                    selected: _emoji == emoji,
                    showCheckmark: false,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                    onSelected: (bool selected) {
                      if (!selected) {
                        return;
                      }
                      HapticFeedback.selectionClick();
                      setState(() {
                        _emoji = emoji;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Accent',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int index = 0; index < AppColors.habitPalette.length; index++)
                  _AccentSwatch(
                    color: AppColors.habitAccent(index),
                    selected: _colorIndex == index,
                    index: index,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        _colorIndex = index;
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: Text(_isEditing ? 'Save changes' : 'Add habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.color,
    required this.selected,
    required this.index,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Accent color ${index + 1}',
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? scheme.onSurface : Colors.transparent,
                  width: 2.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check_rounded, size: 22, color: Colors.white)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
