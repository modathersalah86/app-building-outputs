import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme.dart';

class HabitIconChoice {
  const HabitIconChoice(this.icon, this.label);

  final IconData icon;
  final String label;
}

const List<HabitIconChoice> habitIconChoices = <HabitIconChoice>[
  HabitIconChoice(Icons.self_improvement, 'Stretch'),
  HabitIconChoice(Icons.water_drop_outlined, 'Water'),
  HabitIconChoice(Icons.directions_walk, 'Walk'),
  HabitIconChoice(Icons.menu_book_outlined, 'Read'),
  HabitIconChoice(Icons.checklist_rounded, 'Plan'),
  HabitIconChoice(Icons.fitness_center, 'Workout'),
  HabitIconChoice(Icons.bedtime_outlined, 'Sleep'),
  HabitIconChoice(Icons.spa_outlined, 'Calm'),
  HabitIconChoice(Icons.edit_note, 'Journal'),
  HabitIconChoice(Icons.favorite_border, 'Heart'),
  HabitIconChoice(Icons.music_note_outlined, 'Music'),
  HabitIconChoice(Icons.savings_outlined, 'Savings'),
];

Future<HabitDraft?> showHabitEditor(
  BuildContext context, {
  required HabitStore store,
  Habit? initial,
}) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    showDragHandle: false,
    builder: (sheetContext) {
      final keyboardInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.9,
          minChildSize: 0.58,
          maxChildSize: 0.95,
          snap: true,
          snapSizes: const <double>[0.68, 0.9],
          builder: (context, scrollController) {
            return HabitEditorSheet(
              store: store,
              initial: initial,
              scrollController: scrollController,
            );
          },
        ),
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.store,
    required this.scrollController,
    this.initial,
  });

  final HabitStore store;
  final ScrollController scrollController;
  final Habit? initial;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late IconData _icon;
  late HabitTone _tone;
  late DayPart _dayPart;
  String? _nameError;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _icon = initial?.icon ?? habitIconChoices.first.icon;
    _tone = initial?.tone ?? HabitTone.indigo;
    _dayPart = initial?.dayPart ?? widget.store.suggestedDayPart;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String get _iconLabel {
    for (final choice in habitIconChoices) {
      if (choice.icon == _icon) {
        return choice.label;
      }
    }
    return 'Custom';
  }

  void _close() {
    Navigator.of(context).pop();
  }

  void _selectIcon(IconData icon) {
    if (_icon == icon) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _icon = icon);
  }

  void _selectTone(HabitTone tone) {
    if (_tone == tone) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _tone = tone);
  }

  void _selectDayPart(DayPart part) {
    if (_dayPart == part) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _dayPart = part);
  }

  void _submit() {
    final name = _nameController.text.trim();
    String? error;
    if (name.isEmpty) {
      error = 'Give your habit a short name.';
    } else if (name.length < 2) {
      error = 'Use at least 2 characters.';
    } else if (widget.store.isNameTaken(name, excludeId: widget.initial?.id)) {
      error = 'You already have a habit with this name.';
    }

    if (error != null) {
      setState(() => _nameError = error);
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(
      HabitDraft(name: name, icon: _icon, tone: _tone, dayPart: _dayPart),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final tonePalette = _tone.resolve(scheme, colors);

    return SingleChildScrollView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        24 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _isEditing ? 'Edit habit' : 'New habit',
                      style: textTheme.headlineSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isEditing
                          ? 'Adjust the details that keep this routine working for you.'
                          : 'Small, specific actions are easier to keep.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              IconButton.filledTonal(
                onPressed: _close,
                tooltip: 'Close',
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
            onSubmitted: (_) => _submit(),
            onChanged: (_) {
              if (_nameError != null) {
                setState(() => _nameError = null);
              }
            },
            decoration: InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Read 10 pages',
              errorText: _nameError,
              counterText: '',
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'When will you check in?',
            style: textTheme.titleSmall?.copyWith(color: scheme.onSurface),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: DayPart.values.map((part) {
              final selected = _dayPart == part;
              return ChoiceChip(
                label: Text(part.label),
                avatar: Icon(
                  part.icon,
                  size: 18,
                  color: selected
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
                selected: selected,
                onSelected: (_) => _selectDayPart(part),
                selectedColor: scheme.primaryContainer,
                backgroundColor:
                    scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                checkmarkColor: scheme.onPrimaryContainer,
                labelStyle: textTheme.labelLarge?.copyWith(
                  color:
                      selected ? scheme.onPrimaryContainer : scheme.onSurface,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
                side: BorderSide(
                  color: selected
                      ? Colors.transparent
                      : scheme.outlineVariant.withValues(alpha: 0.7),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Pick an icon',
                  style:
                      textTheme.titleSmall?.copyWith(color: scheme.onSurface),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _iconLabel,
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: habitIconChoices.map((choice) {
              final selected = choice.icon == _icon;
              return _IconOption(
                icon: choice.icon,
                label: choice.label,
                selected: selected,
                selectedContainer: tonePalette.container,
                selectedForeground: tonePalette.onContainer,
                onTap: () => _selectIcon(choice.icon),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Accent color',
                  style:
                      textTheme.titleSmall?.copyWith(color: scheme.onSurface),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _tone.label,
                style: textTheme.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 2,
            runSpacing: 2,
            children: HabitTone.values.map((tone) {
              final palette = tone.resolve(scheme, colors);
              return _ToneOption(
                label: '${tone.label} accent',
                palette: palette,
                selected: tone == _tone,
                onTap: () => _selectTone(tone),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _submit,
            icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
            label: Text(_isEditing ? 'Save changes' : 'Add habit'),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _close,
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

class _IconOption extends StatelessWidget {
  const _IconOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.selectedContainer,
    required this.selectedForeground,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color selectedContainer;
  final Color selectedForeground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: ExcludeSemantics(
          child: Material(
            color: selected
                ? selectedContainer
                : scheme.surfaceContainerHighest.withValues(alpha: 0.55),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: selected ? scheme.primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(
                  icon,
                  size: 24,
                  color:
                      selected ? selectedForeground : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToneOption extends StatelessWidget {
  const _ToneOption({
    required this.label,
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final TonePalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: ExcludeSemantics(
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    width: 42,
                    height: 42,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? scheme.onSurface : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.accent,
                      ),
                      child: selected
                          ? Icon(
                              Icons.check_rounded,
                              size: 20,
                              color: palette.onAccent,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
