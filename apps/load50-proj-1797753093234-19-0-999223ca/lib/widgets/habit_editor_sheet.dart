import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../theme/habit_palette.dart';
import '../utils/date_helpers.dart';

enum _RepeatMode { everyDay, weekdays, custom }

Future<void> openHabitEditor(
  BuildContext context,
  HabitTrackerController controller, {
  Habit? habit,
}) async {
  final bool editing = habit != null;
  final Habit? saved = await showModalBottomSheet<Habit>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return HabitEditorSheet(controller: controller, habit: habit);
    },
  );
  if (saved == null || !context.mounted) {
    return;
  }
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        editing
            ? '${saved.name} updated'
            : '${saved.name} added to your routine',
      ),
    ),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.controller,
    this.habit,
  });

  final HabitTrackerController controller;
  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _cueController;
  late IconData _icon;
  late Color _color;
  late Set<int> _weekdays;
  late _RepeatMode _repeatMode;
  bool _showDayError = false;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final Habit? existing = widget.habit;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _cueController = TextEditingController(text: existing?.cue ?? '');
    _icon = existing?.icon ?? habitIconOptions.first.icon;
    _color = existing?.color ?? habitTones.first.color;
    _weekdays = <int>{...(existing?.weekdays ?? allWeekdays)};
    _repeatMode = _modeFor(_weekdays);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cueController.dispose();
    super.dispose();
  }

  _RepeatMode _modeFor(Set<int> days) {
    if (days.length == 7 && days.containsAll(allWeekdays)) {
      return _RepeatMode.everyDay;
    }
    if (days.length == 5 && days.every(weekdaySet.contains)) {
      return _RepeatMode.weekdays;
    }
    return _RepeatMode.custom;
  }

  void _selectMode(_RepeatMode mode) {
    setState(() {
      _repeatMode = mode;
      _showDayError = false;
      switch (mode) {
        case _RepeatMode.everyDay:
          _weekdays = <int>{...allWeekdays};
        case _RepeatMode.weekdays:
          _weekdays = <int>{...weekdaySet};
        case _RepeatMode.custom:
          if (_weekdays.isEmpty) {
            _weekdays = <int>{...allWeekdays};
          }
      }
    });
    HapticFeedback.selectionClick();
  }

  void _toggleDay(int day) {
    setState(() {
      if (_weekdays.contains(day)) {
        _weekdays.remove(day);
      } else {
        _weekdays.add(day);
      }
      _showDayError = _weekdays.isEmpty;
    });
    HapticFeedback.selectionClick();
  }

  Set<int> get _selectedWeekdays {
    switch (_repeatMode) {
      case _RepeatMode.everyDay:
        return allWeekdays;
      case _RepeatMode.weekdays:
        return weekdaySet;
      case _RepeatMode.custom:
        return _weekdays;
    }
  }

  void _save() {
    final bool formValid = _formKey.currentState?.validate() ?? false;
    final bool noDays = _repeatMode == _RepeatMode.custom && _weekdays.isEmpty;
    if (noDays) {
      setState(() {
        _showDayError = true;
      });
    }
    if (!formValid || noDays) {
      return;
    }

    final String name = _nameController.text.trim();
    final String cue = _cueController.text.trim();
    final Set<int> weekdays = _selectedWeekdays;
    final Habit saved;

    if (_isEditing) {
      saved = widget.habit!.copyWith(
        name: name,
        icon: _icon,
        color: _color,
        weekdays: weekdays,
        cue: cue,
      );
      widget.controller.updateHabit(saved);
    } else {
      saved = widget.controller.addHabit(
        name: name,
        icon: _icon,
        color: _color,
        weekdays: weekdays,
        cue: cue,
      );
    }

    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final MediaQueryData media = MediaQuery.of(context);
    final double maxHeight =
        (media.size.height - media.viewInsets.bottom) * 0.9;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  _isEditing ? 'Edit habit' : 'New habit',
                  style: text.headlineSmall?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _isEditing
                      ? 'Tune the details so it still feels easy to do.'
                      : 'Keep it small and specific so it is easy to check off.',
                  style: text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  maxLength: 40,
                  decoration: const InputDecoration(
                    labelText: 'Habit name',
                    hintText: 'e.g. Stretch for five minutes',
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Give this habit a short name.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _cueController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  maxLength: 60,
                  onFieldSubmitted: (_) => _save(),
                  decoration: const InputDecoration(
                    labelText: 'Cue or trigger',
                    hintText: 'Optional, e.g. after breakfast',
                  ),
                ),
                const SizedBox(height: 12),
                _SectionLabel(label: 'Choose an icon', textTheme: text),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: habitIconOptions.map((HabitIconOption option) {
                    return _IconChoice(
                      option: option,
                      selected: option.icon == _icon,
                      onTap: () {
                        setState(() {
                          _icon = option.icon;
                        });
                        HapticFeedback.selectionClick();
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                _SectionLabel(label: 'Pick a color', textTheme: text),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: 216,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: habitTones.map((HabitTone tone) {
                        return _ToneChoice(
                          tone: tone,
                          selected: tone.color == _color,
                          onTap: () {
                            setState(() {
                              _color = tone.color;
                            });
                            HapticFeedback.selectionClick();
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _SectionLabel(label: 'Repeat', textTheme: text),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('Every day'),
                      selected: _repeatMode == _RepeatMode.everyDay,
                      onSelected: (_) => _selectMode(_RepeatMode.everyDay),
                    ),
                    ChoiceChip(
                      label: const Text('Weekdays'),
                      selected: _repeatMode == _RepeatMode.weekdays,
                      onSelected: (_) => _selectMode(_RepeatMode.weekdays),
                    ),
                    ChoiceChip(
                      label: const Text('Custom'),
                      selected: _repeatMode == _RepeatMode.custom,
                      onSelected: (_) => _selectMode(_RepeatMode.custom),
                    ),
                  ],
                ),
                if (_repeatMode == _RepeatMode.custom) ...<Widget>[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List<Widget>.generate(7, (int index) {
                      final int day = index + 1;
                      return FilterChip(
                        label: Text(weekdayShort(day)),
                        selected: _weekdays.contains(day),
                        onSelected: (_) => _toggleDay(day),
                      );
                    }),
                  ),
                  if (_showDayError)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(
                            Icons.error_outline_rounded,
                            size: 18,
                            color: colors.error,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Pick at least one day to repeat on.',
                              style: text.bodySmall?.copyWith(
                                color: colors.error,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _save,
                  icon: Icon(
                    _isEditing ? Icons.check_rounded : Icons.add_rounded,
                  ),
                  label: Text(_isEditing ? 'Save changes' : 'Add habit'),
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
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.textTheme});

  final String label;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final HabitIconOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label} icon',
      child: Tooltip(
        message: option.label,
        excludeFromSemantics: true,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected
                    ? colors.primaryContainer
                    : colors.surfaceContainerHighest.withValues(alpha: 0.6),
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? colors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  customBorder: const CircleBorder(),
                  child: Center(
                    child: Icon(
                      option.icon,
                      size: 24,
                      color: selected
                          ? colors.onPrimaryContainer
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
            if (selected)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 17,
                    color: colors.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ToneChoice extends StatelessWidget {
  const _ToneChoice({
    required this.tone,
    required this.selected,
    required this.onTap,
  });

  final HabitTone tone;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: '${tone.label} color',
      child: Tooltip(
        message: tone.label,
        excludeFromSemantics: true,
        child: SizedBox(
          width: 48,
          height: 48,
          child: InkResponse(
            onTap: onTap,
            radius: 24,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 42,
                height: 42,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? colors.onSurface : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tone.color,
                    shape: BoxShape.circle,
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 19,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
