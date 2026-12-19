import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/habit_store.dart';

const List<String> _emojiChoices = <String>[
  '📚',
  '💧',
  '🏃',
  '🧘',
  '🥗',
  '😴',
  '✍️',
  '🎯',
  '🎸',
  '🧹',
  '☀️',
  '💊',
];

const List<Color> _colorChoices = <Color>[
  Color(0xFF3F7D5B),
  Color(0xFF2F6DA8),
  Color(0xFFB15C2E),
  Color(0xFF7A4EAB),
  Color(0xFFB23A5B),
  Color(0xFF3E7C7C),
];

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (BuildContext context) => AddHabitSheet(store: store),
  );
}

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, required this.store});

  final HabitStore store;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  String _selectedEmoji = _emojiChoices.first;
  Color _selectedColor = _colorChoices.first;

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    HapticFeedback.mediumImpact();
    widget.store.addHabit(
      name: name,
      emoji: _selectedEmoji,
      color: _selectedColor,
    );
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$name added')));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'New habit',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Give it a short name, an icon, and a color.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Read 10 pages',
                counterText: '',
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Pick an icon',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final String emoji in _emojiChoices)
                  _EmojiChoice(
                    emoji: emoji,
                    selected: emoji == _selectedEmoji,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedEmoji = emoji);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Pick a color',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: <Widget>[
                for (int i = 0; i < _colorChoices.length; i++)
                  _ColorChoice(
                    color: _colorChoices[i],
                    selected: _colorChoices[i] == _selectedColor,
                    label: 'Color ${i + 1}',
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedColor = _colorChoices[i]);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _canSubmit ? _submit : null,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Add habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmojiChoice extends StatelessWidget {
  const _EmojiChoice({
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Habit icon $emoji',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          alignment: Alignment.center,
          child: Text(emoji, style: const TextStyle(fontSize: 22)),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const _ColorChoice({
    required this.color,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final Color foreground =
        color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.onSurface : Colors.transparent,
              width: 3,
            ),
          ),
          alignment: Alignment.center,
          child: selected
              ? Icon(Icons.check_rounded, size: 22, color: foreground)
              : null,
        ),
      ),
    );
  }
}
