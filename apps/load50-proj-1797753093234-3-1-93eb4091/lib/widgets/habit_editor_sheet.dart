import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_scope.dart';
import '../theme/app_theme.dart';

class HabitSymbol {
  const HabitSymbol(this.emoji, this.label);

  final String emoji;
  final String label;
}

const List<HabitSymbol> habitSymbols = [
  HabitSymbol('🌱', 'Sprout'),
  HabitSymbol('💧', 'Water drop'),
  HabitSymbol('📖', 'Open book'),
  HabitSymbol('🚶', 'Walking'),
  HabitSymbol('🧘', 'Meditation'),
  HabitSymbol('🏃', 'Runner'),
  HabitSymbol('🥗', 'Salad bowl'),
  HabitSymbol('😴', 'Sleeping face'),
  HabitSymbol('✍️', 'Writing hand'),
  HabitSymbol('🎸', 'Guitar'),
  HabitSymbol('☀️', 'Sun'),
  HabitSymbol('💊', 'Pill'),
];

Future<void> showHabitEditor(BuildContext context, {Habit? habit}) {
  final scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: scheme.surfaceContainerLow,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.92,
        minChildSize: 0.65,
        maxChildSize: 0.92,
        snap: true,
        snapSizes: const [0.65, 0.92],
        builder: (context, scrollController) {
          return HabitEditorSheet(
            habit: habit,
            scrollController: scrollController,
          );
        },
      );
    },
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({
    super.key,
    required this.habit,
    required this.scrollController,
  });

  final Habit? habit;
  final ScrollController scrollController;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _cueController;
  late String _emoji;
  late int _colorIndex;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.habit?.name ?? '');
    _cueController = TextEditingController(text: widget.habit?.cue ?? '');
    _emoji = widget.habit?.emoji ?? habitSymbols.first.emoji;
    final initialColor = widget.habit?.colorIndex ?? 0;
    _colorIndex = initialColor >= 0 && initialColor < habitAccents.length
        ? initialColor
        : 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cueController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final store = HabitScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final name = _nameController.text.trim();
    final cue = _cueController.text.trim();

    if (_isEditing) {
      store.updateHabit(
        widget.habit!.id,
        name: name,
        emoji: _emoji,
        cue: cue,
        colorIndex: _colorIndex,
      );
    } else {
      store.addHabit(
        name: name,
        emoji: _emoji,
        cue: cue,
        colorIndex: _colorIndex,
      );
    }

    HapticFeedback.mediumImpact();
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Habit updated.'
                : 'Habit added to your daily checklist.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 180);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom;

    return Form(
      key: _formKey,
      child: ListView(
        controller: widget.scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          24,
          4,
          24,
          24 + bottomInset + bottomPadding,
        ),
        children: [
          Text(
            _isEditing ? 'Edit habit' : 'New habit',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _isEditing
                ? 'Adjust the details to keep it yours.'
                : 'Small steps, repeated daily.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _nameController,
            autofocus: !_isEditing,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            maxLength: 40,
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'For example, stretch for five minutes',
              prefixIcon: Icon(Icons.edit_outlined),
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) {
                return 'Give this habit a short name.';
              }
              if (text.length > 40) {
                return 'Keep the name to 40 characters or fewer.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _cueController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 40,
            onFieldSubmitted: (_) => _save(),
            decoration: const InputDecoration(
              labelText: 'Anchor (optional)',
              hintText: 'When or where? For example, after breakfast',
              prefixIcon: Icon(Icons.push_pin_outlined),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Pick a symbol',
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final symbol in habitSymbols)
                _SymbolChoice(
                  symbol: symbol,
                  selected: symbol.emoji == _emoji,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _emoji = symbol.emoji);
                  },
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Choose an accent',
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var index = 0; index < habitAccents.length; index++)
                _AccentChoice(
                  index: index,
                  selected: index == _colorIndex,
                  duration: duration,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _colorIndex = index);
                  },
                ),
            ],
          ),
          const SizedBox(height: 32),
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
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SymbolChoice extends StatelessWidget {
  const _SymbolChoice({
    required this.symbol,
    required this.selected,
    required this.onTap,
  });

  final HabitSymbol symbol;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: '${symbol.label} symbol',
      child: ExcludeSemantics(
        child: Material(
          color: selected
              ? scheme.primaryContainer
              : scheme.surfaceContainerHighest,
          shape: CircleBorder(
            side: BorderSide(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 52,
              height: 52,
              child: Center(
                child: Text(
                  symbol.emoji,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontSize: 24, height: 1.0),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccentChoice extends StatelessWidget {
  const _AccentChoice({
    required this.index,
    required this.selected,
    required this.duration,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = habitAccentAt(index);
    final accentContainer = habitAccentContainer(context, index);
    final accentOnContainer = habitAccentOnContainer(context, index);
    return Semantics(
      button: true,
      selected: selected,
      label: '${accent.name} accent',
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: accentContainer,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? scheme.onSurface
                  : scheme.outlineVariant.withValues(alpha: 0.7),
              width: selected ? 3 : 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      color: accentOnContainer,
                      size: 24,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}
