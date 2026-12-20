import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../utils/date_helpers.dart';

/// Emoji options offered in the habit editor. Each has a short semantic label
/// for screen readers.
const List<({String emoji, String label})> habitEmojiChoices =
    <({String emoji, String label})>[
  (emoji: '🌱', label: 'Sprout'),
  (emoji: '💧', label: 'Water drop'),
  (emoji: '🧘', label: 'Meditation'),
  (emoji: '📖', label: 'Open book'),
  (emoji: '🚶', label: 'Walking'),
  (emoji: '🏃', label: 'Running'),
  (emoji: '🥗', label: 'Salad bowl'),
  (emoji: '😴', label: 'Sleeping face'),
  (emoji: '✍️', label: 'Writing hand'),
  (emoji: '🎸', label: 'Guitar'),
  (emoji: '🧹', label: 'Broom'),
  (emoji: '🧠', label: 'Brain'),
];

/// Opens the add/edit habit sheet and shows a confirmation snack bar when a
/// change is saved.
Future<void> showHabitFormSheet(
  BuildContext context,
  HabitStore store, {
  Habit? habit,
}) async {
  final scheme = Theme.of(context).colorScheme;
  final size = MediaQuery.sizeOf(context);
  final messenger = ScaffoldMessenger.of(context);
  final isEditing = habit != null;

  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: size.height * 0.92,
    ),
    builder: (sheetContext) => HabitFormSheet(store: store, existing: habit),
  );

  if (saved == true && messenger.mounted) {
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(isEditing ? 'Habit updated' : 'Habit added'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({super.key, required this.store, this.existing});

  final HabitStore store;
  final Habit? existing;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  late final TextEditingController _nameController;
  late String _emoji;
  late HabitTime _timeOfDay;
  late Set<int> _weekdays;
  String? _nameError;
  String? _daysError;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _emoji = existing?.emoji ?? habitEmojiChoices.first.emoji;
    _timeOfDay = existing?.timeOfDay ?? HabitTime.anytime;
    _weekdays = <int>{
      ...?existing?.weekdays,
    };
    if (existing == null) {
      _weekdays.addAll(const <int>[1, 2, 3, 4, 5, 6, 7]);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _selectEmoji(String emoji) {
    HapticFeedback.selectionClick();
    setState(() => _emoji = emoji);
  }

  void _selectTime(HabitTime time) {
    HapticFeedback.selectionClick();
    setState(() => _timeOfDay = time);
  }

  void _toggleWeekday(int weekday) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_weekdays.add(weekday)) {
        _weekdays.remove(weekday);
      }
      _daysError = null;
    });
  }

  void _selectEveryDay() {
    HapticFeedback.selectionClick();
    setState(() {
      _weekdays = <int>{1, 2, 3, 4, 5, 6, 7};
      _daysError = null;
    });
  }

  void _save() {
    final name = _nameController.text.trim();
    final hasName = name.isNotEmpty;
    final hasDays = _weekdays.isNotEmpty;
    if (!hasName || !hasDays) {
      HapticFeedback.selectionClick();
      setState(() {
        _nameError = hasName ? null : 'Give this habit a short name.';
        _daysError = hasDays ? null : 'Pick at least one day.';
      });
      return;
    }

    final existing = widget.existing;
    if (existing == null) {
      widget.store.addHabit(
        name: name,
        emoji: _emoji,
        timeOfDay: _timeOfDay,
        weekdays: _weekdays,
      );
    } else {
      widget.store.updateHabit(
        existing.copyWith(
          name: name,
          emoji: _emoji,
          timeOfDay: _timeOfDay,
          weekdays: Set<int>.of(_weekdays),
        ),
      );
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              _isEditing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _isEditing
                  ? 'Adjust the details so it fits your day.'
                  : 'Keep it small and specific so it is easy to repeat.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onChanged: (_) {
                if (_nameError != null) {
                  setState(() => _nameError = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Drink a glass of water',
                errorText: _nameError,
                counterText: '',
                prefixIcon: const Icon(Icons.edit_outlined),
              ),
            ),
            const SizedBox(height: 20),
            const _FieldLabel('Pick an icon'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final choice in habitEmojiChoices)
                  _EmojiChoice(
                    choice: choice,
                    selected: _emoji == choice.emoji,
                    onTap: () => _selectEmoji(choice.emoji),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            const _FieldLabel('When will you do it?'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final time in HabitTime.values)
                  _TimeChoiceChip(
                    time: time,
                    selected: _timeOfDay == time,
                    onSelected: () => _selectTime(time),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: <Widget>[
                const Expanded(child: _FieldLabel('Repeat on')),
                TextButton(
                  onPressed: _selectEveryDay,
                  child: const Text('Every day'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 8,
              children: <Widget>[
                for (var index = 0; index < 7; index++)
                  _WeekdayChip(
                    weekday: index + 1,
                    selected: _weekdays.contains(index + 1),
                    onSelected: () => _toggleWeekday(index + 1),
                  ),
              ],
            ),
            if (_daysError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.error_outline, size: 16, color: scheme.error),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _daysError!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: Icon(
                  _isEditing ? Icons.check_rounded : Icons.add_rounded,
                ),
                label: Text(_isEditing ? 'Save changes' : 'Add habit'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.titleSmall?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _EmojiChoice extends StatelessWidget {
  const _EmojiChoice({
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  final ({String emoji, String label}) choice;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${choice.label} icon',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        width: 52,
        height: 52,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color:
              selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Center(
              child: ExcludeSemantics(
                child: Text(
                  choice.emoji,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontSize: 24, height: 1),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeChoiceChip extends StatelessWidget {
  const _TimeChoiceChip({
    required this.time,
    required this.selected,
    required this.onSelected,
  });

  final HabitTime time;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onSelected(),
      tooltip: '${time.label} habits',
      showCheckmark: false,
      avatar: Icon(
        time.icon,
        size: 18,
        color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
      ),
      side: BorderSide(
        color: selected ? scheme.primary : scheme.outlineVariant,
      ),
      label: Text(
        time.label,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _WeekdayChip extends StatelessWidget {
  const _WeekdayChip({
    required this.weekday,
    required this.selected,
    required this.onSelected,
  });

  final int weekday;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilterChip(
      selected: selected,
      onSelected: (_) => onSelected(),
      tooltip: weekdayFullNames[weekday - 1],
      showCheckmark: false,
      side: BorderSide(
        color: selected ? scheme.primary : scheme.outlineVariant,
      ),
      label: Text(
        weekdayInitials[weekday - 1],
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}
