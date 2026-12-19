import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

/// Values returned by [HabitEditorSheet] when the user saves.
class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.iconIndex,
    required this.weekdays,
  });

  final String name;
  final int iconIndex;
  final Set<int> weekdays;
}

/// Modal bottom sheet for creating or editing a habit.
///
/// It snaps between two detents (a comfortable form height and an expanded
/// height) and keeps the primary action pinned above the keyboard.
class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _iconIndex;
  late final Set<int> _weekdays;
  bool _showWeekdayError = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final Habit? habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _iconIndex = habit?.iconIndex ?? 0;
    _weekdays =
        Set<int>.of(habit?.weekdays ?? const <int>{1, 2, 3, 4, 5, 6, 7});
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _toggleWeekday(int day) {
    setState(() {
      if (_weekdays.contains(day)) {
        _weekdays.remove(day);
      } else {
        _weekdays.add(day);
      }
      if (_weekdays.isNotEmpty) {
        _showWeekdayError = false;
      }
    });
    HapticFeedback.selectionClick();
  }

  void _submit() {
    final bool formValid = _formKey.currentState?.validate() ?? false;
    final bool weekdaysValid = _weekdays.isNotEmpty;
    if (!weekdaysValid) {
      setState(() => _showWeekdayError = true);
    }
    if (!formValid || !weekdaysValid) {
      HapticFeedback.lightImpact();
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(
      HabitDraft(
        name: _nameController.text.trim(),
        iconIndex: _iconIndex,
        weekdays: Set<int>.unmodifiable(_weekdays),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      snap: true,
      snapSizes: const <double>[0.88, 0.95],
      builder: (BuildContext context, ScrollController scrollController) {
        return Material(
          color: scheme.surfaceContainerHigh,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    children: <Widget>[
                      Text(
                        _isEditing ? 'Edit habit' : 'New habit',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isEditing
                            ? 'Update the name, icon, or the days it repeats.'
                            : 'Pick something small you can repeat each day.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _nameController,
                        autofocus: true,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.done,
                        inputFormatters: <TextInputFormatter>[
                          LengthLimitingTextInputFormatter(40),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Habit name',
                          hintText: 'e.g. Drink a glass of water',
                          prefixIcon: Icon(Icons.edit_outlined),
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter a name for this habit';
                          }
                          return null;
                        },
                        onFieldSubmitted: (String _) => _submit(),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Icon',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (var i = 0; i < kHabitIconChoices.length; i++)
                            ChoiceChip(
                              label: Text(kHabitIconChoices[i].label),
                              avatar: Icon(
                                kHabitIconChoices[i].icon,
                                size: 18,
                              ),
                              selected: _iconIndex == i,
                              side: _iconIndex == i
                                  ? BorderSide.none
                                  : BorderSide(color: scheme.outlineVariant),
                              onSelected: (bool _) {
                                setState(() => _iconIndex = i);
                                HapticFeedback.selectionClick();
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Repeat on',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Choose the days this habit appears on your checklist.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          for (var day = 1; day <= 7; day++)
                            _WeekdayChip(
                              label: kWeekdayShort[day - 1],
                              selected: _weekdays.contains(day),
                              onTap: () => _toggleWeekday(day),
                            ),
                        ],
                      ),
                      if (_showWeekdayError) ...<Widget>[
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Icon(
                                Icons.error_outline_rounded,
                                size: 18,
                                color: scheme.error,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Pick at least one day of the week.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.error,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  border: Border(
                    top: BorderSide(
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _submit,
                            child: Text(_isEditing ? 'Save' : 'Add habit'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WeekdayChip extends StatelessWidget {
  const _WeekdayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return FilterChip(
      label: Text(label),
      selected: selected,
      showCheckmark: true,
      side:
          selected ? BorderSide.none : BorderSide(color: scheme.outlineVariant),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      onSelected: (bool _) => onTap(),
    );
  }
}
