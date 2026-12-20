import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_tracker_controller.dart';

Future<void> openWeeklyGoalSheet(
  BuildContext context,
  HabitTrackerController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) {
      return WeeklyGoalSheet(controller: controller);
    },
  );
}

class WeeklyGoalSheet extends StatefulWidget {
  const WeeklyGoalSheet({super.key, required this.controller});

  final HabitTrackerController controller;

  @override
  State<WeeklyGoalSheet> createState() => _WeeklyGoalSheetState();
}

class _WeeklyGoalSheetState extends State<WeeklyGoalSheet> {
  static const List<int> _presets = <int>[60, 70, 80, 90];

  late int _value;

  @override
  void initState() {
    super.initState();
    _value = widget.controller.weeklyGoalPercent;
  }

  void _setValue(int next, {bool announce = true}) {
    if (next == _value) {
      return;
    }
    setState(() {
      _value = next;
    });
    if (announce) {
      HapticFeedback.selectionClick();
    }
  }

  String _toneLabel(int value) {
    switch (value) {
      case 50:
        return 'A gentle pace';
      case 60:
        return 'Building a rhythm';
      case 70:
        return 'Steady progress';
      case 80:
        return 'Strong consistency';
      case 90:
        return 'Laser focused';
      case 100:
        return 'Every single check-in';
      default:
        return 'Your pace, your call';
    }
  }

  void _save() {
    widget.controller.setWeeklyGoal(_value);
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final MediaQueryData media = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.88),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Weekly goal',
                style: text.headlineSmall?.copyWith(color: colors.onSurface),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose how much of your scheduled load you want to check off over the last 7 days.',
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: <Widget>[
                    Text(
                      '$_value%',
                      style: text.displayMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'of scheduled check-ins',
                      textAlign: TextAlign.center,
                      style: text.labelLarge?.copyWith(
                        color:
                            colors.onPrimaryContainer.withValues(alpha: 0.86),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _toneLabel(_value),
                      textAlign: TextAlign.center,
                      style: text.titleMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Slider(
                value: _value.toDouble(),
                min: 50,
                max: 100,
                divisions: 10,
                label: '$_value%',
                semanticFormatterCallback: (double value) =>
                    '${value.round()} percent',
                onChanged: (double next) => _setValue(next.round()),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      '50%',
                      style: text.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '100%',
                      style: text.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _presets.map((int preset) {
                  return ChoiceChip(
                    label: Text('$preset%'),
                    selected: _value == preset,
                    onSelected: (_) => _setValue(preset),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Save goal'),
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
    );
  }
}
