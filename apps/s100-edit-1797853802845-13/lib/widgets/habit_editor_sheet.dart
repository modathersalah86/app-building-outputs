import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/app_theme.dart';

Future<void> showHabitEditorSheet(
  BuildContext context, {
  required HabitStore store,
  Habit? habit,
}) async {
  final HabitDraft? draft = await showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (BuildContext sheetContext) {
      final double bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;

      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.82,
          minChildSize: 0.56,
          maxChildSize: 0.95,
          snap: true,
          snapSizes: const <double>[0.6, 0.82, 0.95],
          builder: (
            BuildContext sheetContext,
            ScrollController scrollController,
          ) {
            final ColorScheme scheme = Theme.of(sheetContext).colorScheme;
            return Material(
              color: scheme.surfaceContainerLow,
              elevation: 0,
              clipBehavior: Clip.antiAlias,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: HabitEditorSheet(
                initialHabit: habit,
                scrollController: scrollController,
              ),
            );
          },
        ),
      );
    },
  );

  if (draft == null) {
    return;
  }

  if (habit == null) {
    store.addHabit(draft);
  } else {
    store.updateHabit(habit.id, draft);
  }
  HapticFeedback.mediumImpact();

  if (!context.mounted) {
    return;
  }
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(habit == null ? 'Habit added' : 'Habit updated')),
    );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    this.initialHabit,
    this.scrollController,
  });

  final Habit? initialHabit;
  final ScrollController? scrollController;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  late final TextEditingController _nameController;
  late IconData _selectedIcon;
  late HabitTone _selectedTone;
  String? _errorText;

  bool get _isEditing => widget.initialHabit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialHabit?.name ?? '',
    );
    _selectedIcon = widget.initialHabit?.icon ?? HabitIcons.choices.first;
    _selectedTone = widget.initialHabit?.tone ?? HabitTone.teal;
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
        _errorText = 'Give this habit a short name.';
      });
      return;
    }

    Navigator.of(context)
        .pop(HabitDraft(name: name, icon: _selectedIcon, tone: _selectedTone));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 4),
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
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
            children: <Widget>[
              Text(
                _isEditing ? 'Edit habit' : 'New habit',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                _isEditing
                    ? 'Adjust the name, icon, or accent.'
                    : 'Pick something small enough for a busy day.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                autofocus: false,
                maxLength: 36,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onChanged: (String value) {
                  if (_errorText != null && value.trim().isNotEmpty) {
                    setState(() {
                      _errorText = null;
                    });
                  }
                },
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Stretch for 5 minutes',
                  errorText: _errorText,
                  counterText: '',
                  prefixIcon: const Icon(Icons.edit_outlined),
                ),
              ),
              const SizedBox(height: 20),
              Text('Choose an icon', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (int index = 0;
                      index < HabitIcons.choices.length;
                      index++)
                    _IconChoice(
                      icon: HabitIcons.choices[index],
                      selected: _selectedIcon == HabitIcons.choices[index],
                      label: 'Habit icon ${index + 1}',
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedIcon = HabitIcons.choices[index];
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Accent', style: theme.textTheme.titleMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  for (final HabitTone tone in HabitTone.values)
                    _ToneChoice(
                      tone: tone,
                      selected: _selectedTone == tone,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedTone = tone;
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 28),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: Icon(
                        _isEditing ? Icons.check_rounded : Icons.add_rounded,
                      ),
                      label: Text(_isEditing ? 'Save changes' : 'Add habit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.icon,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? scheme.primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: Icon(
              icon,
              color: selected
                  ? scheme.onPrimaryContainer
                  : scheme.onSurfaceVariant,
            ),
          ),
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final Color color = habitToneColor(tone, scheme);

    return Semantics(
      button: true,
      selected: selected,
      label: '${tone.label} accent',
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.onSurface : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      size: 22,
                      color: onHabitToneColor(tone, scheme),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
