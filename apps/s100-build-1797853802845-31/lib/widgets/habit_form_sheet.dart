import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

class HabitDraft {
  const HabitDraft({required this.name, required this.emoji});

  final String name;
  final String emoji;
}

Future<HabitDraft?> showHabitSheet(
  BuildContext context, {
  Habit? habit,
}) {
  final scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          minChildSize: 0.55,
          maxChildSize: 0.95,
          snap: true,
          snapSizes: const <double>[0.78, 0.95],
          builder: (context, scrollController) {
            return Material(
              color: scheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              clipBehavior: Clip.antiAlias,
              child: HabitFormSheet(
                habit: habit,
                scrollController: scrollController,
              ),
            );
          },
        ),
      );
    },
  );
}

class HabitFormSheet extends StatefulWidget {
  const HabitFormSheet({super.key, this.habit, this.scrollController});

  final Habit? habit;
  final ScrollController? scrollController;

  @override
  State<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<HabitFormSheet> {
  static const List<String> _emojis = <String>[
    '💧',
    '🚶',
    '📖',
    '🧘',
    '🥗',
    '😴',
    '💪',
    '🌿',
    '🎯',
    '✍️',
    '🎨',
    '🎵',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  late String _selectedEmoji;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habit?.name ?? '');
    _selectedEmoji = widget.habit?.emoji ?? _emojis.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(
      HabitDraft(
        name: _controller.text.trim(),
        emoji: _selectedEmoji,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final editing = widget.habit != null;

    return SingleChildScrollView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(
        24,
        12,
        24,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Text(
              editing ? 'Edit habit' : 'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Keep it small and repeatable.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _controller,
              autofocus: !editing,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 48,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Read for 20 minutes',
                prefixIcon: Icon(Icons.edit_outlined),
                counterText: '',
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return 'Give this habit a short name.';
                }
                if (text.length > 48) {
                  return 'Keep it under 48 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            Text(
              'Pick an icon',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _emojis.map((emoji) {
                final selected = emoji == _selectedEmoji;
                return ChoiceChip(
                  label: Text(
                    emoji,
                    style: const TextStyle(fontSize: 22),
                  ),
                  selected: selected,
                  showCheckmark: false,
                  labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (_) {
                    setState(() => _selectedEmoji = emoji);
                    HapticFeedback.selectionClick();
                  },
                );
              }).toList(growable: false),
            ),
            const SizedBox(height: 24),
            Row(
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
                    child: Text(editing ? 'Save' : 'Add habit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
