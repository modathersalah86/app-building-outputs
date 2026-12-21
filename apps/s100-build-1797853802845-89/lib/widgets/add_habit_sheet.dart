import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';

const List<String> _emojiChoices = <String>[
  '💧',
  '🚶',
  '📖',
  '🧘',
  '🌙',
  '🥗',
  '🏋️',
  '✍️',
  '🎯',
  '🎸',
  '🧹',
  '☀️',
];

Future<void> showAddHabitSheet(
  BuildContext context,
  HabitStore store,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _AddHabitSheet(store: store),
  );
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet({required this.store});

  final HabitStore store;

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String _selectedEmoji = _emojiChoices.first;
  bool _submitted = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_submitted) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    _submitted = true;
    HapticFeedback.mediumImpact();
    widget.store.addHabit(
      name: _controller.text,
      emoji: _selectedEmoji,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'New habit',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Pick a symbol and give it a short name.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _controller,
                autofocus: true,
                maxLength: 40,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Walk 20 minutes',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Give your habit a name';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 8),
              Text(
                'Symbol',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final emoji in _emojiChoices)
                    ChoiceChip(
                      label: Text(
                        emoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                      selected: emoji == _selectedEmoji,
                      showCheckmark: false,
                      onSelected: (_) {
                        setState(() {
                          _selectedEmoji = emoji;
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add habit'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
