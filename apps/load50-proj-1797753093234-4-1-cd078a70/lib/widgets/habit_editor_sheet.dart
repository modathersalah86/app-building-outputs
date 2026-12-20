import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../models/habit_icons.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';

const List<String> _iconLabels = <String>[
  'Walk',
  'Book',
  'Water',
  'Meditation',
  'Fitness',
  'Sleep',
  'Journal',
  'Savings',
  'Nature',
  'Music',
  'Art',
  'Cleaning',
];

Future<bool?> showHabitEditor(
  BuildContext context, {
  required HabitStore store,
  Habit? habit,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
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
  static const int _accentCount = 4;

  late final TextEditingController _nameController;
  late IconData _icon;
  late int _accentIndex;

  bool get _isEditing => widget.habit != null;

  bool get _canSave => _nameController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    final Habit? habit = widget.habit;
    _nameController = TextEditingController(text: habit?.name ?? '');
    _icon = habit?.icon ??
        habitIconChoices[widget.store.habitCount % habitIconChoices.length];
    _accentIndex =
        (habit?.accentIndex ?? widget.store.habitCount) % _accentCount;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _selectIcon(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      _icon = habitIconChoices[index];
    });
  }

  void _selectAccent(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      _accentIndex = index;
    });
  }

  void _save() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    if (_isEditing) {
      HapticFeedback.lightImpact();
      widget.store.updateHabit(
        widget.habit!.id,
        name: name,
        icon: _icon,
        accentIndex: _accentIndex,
      );
    } else {
      HapticFeedback.mediumImpact();
      widget.store.addHabit(
        name: name,
        icon: _icon,
        accentIndex: _accentIndex,
      );
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isDark = theme.brightness == Brightness.dark;
    final List<HabitAccentColors> accents = habitAccentsOf(context);
    final HabitAccentColors accent = accents[_accentIndex % accents.length];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.86,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        snap: true,
        snapSizes: const <double>[0.86, 0.95],
        builder: (BuildContext context, ScrollController scrollController) {
          return ListView(
            controller: scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
            children: <Widget>[
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: accent.color.withValues(
                        alpha: isDark ? 0.24 : 0.14,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Icon(_icon, color: accent.color, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _isEditing ? 'Edit habit' : 'New habit',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isEditing
                              ? 'Update how this habit shows up.'
                              : 'Add it to your daily checklist.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                autofocus: !_isEditing,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                maxLength: 36,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _save(),
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Read 10 pages',
                  helperText: 'Short and specific works best.',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Pick an icon',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  for (int index = 0;
                      index < habitIconChoices.length;
                      index += 1)
                    _IconOption(
                      icon: habitIconChoices[index],
                      label: _iconLabels[index],
                      selected: _icon == habitIconChoices[index],
                      onTap: () => _selectIcon(index),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Pick a color',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 12,
                children: <Widget>[
                  for (int index = 0; index < accents.length; index += 1)
                    _AccentOption(
                      accent: accents[index],
                      label: 'Color ${index + 1} of ${accents.length}',
                      selected: _accentIndex % accents.length == index,
                      onTap: () => _selectAccent(index),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _canSave ? _save : null,
                  icon: Icon(
                    _isEditing ? Icons.check_rounded : Icons.add_task_rounded,
                  ),
                  label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _IconOption extends StatelessWidget {
  const _IconOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label icon',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? scheme.primary : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(
              icon,
              size: 26,
              color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _AccentOption extends StatelessWidget {
  const _AccentOption({
    required this.accent,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final HabitAccentColors accent;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: accent.color,
        shape: CircleBorder(
          side: BorderSide(
            color: selected ? scheme.onSurface : Colors.transparent,
            width: 3,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 52,
            height: 52,
            child: selected
                ? Icon(Icons.check_rounded, color: accent.onColor, size: 26)
                : null,
          ),
        ),
      ),
    );
  }
}
