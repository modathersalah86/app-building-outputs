import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker_controller.dart';
import '../widgets/habit_editor_sheet.dart';
import 'habits_page.dart';
import 'progress_page.dart';
import 'today_page.dart';

/// Hosts the three peer sections behind a Material 3 [NavigationBar] and owns
/// the in-memory habit controller.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final HabitTrackerController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = HabitTrackerController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectDestination(int index) {
    if (index == _index) {
      return;
    }
    setState(() => _index = index);
  }

  void _goToToday() {
    HapticFeedback.lightImpact();
    setState(() => _index = 0);
  }

  void _showMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          duration: Duration(seconds: action == null ? 4 : 6),
        ),
      );
  }

  Future<void> _openHabitEditor({Habit? habit}) async {
    HapticFeedback.lightImpact();
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final HabitDraft? draft = await showModalBottomSheet<HabitDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: scheme.scrim.withValues(alpha: 0.4),
      builder: (BuildContext sheetContext) => HabitEditorSheet(habit: habit),
    );
    if (!mounted || draft == null) {
      return;
    }
    if (habit == null) {
      _controller.addHabit(
        name: draft.name,
        iconIndex: draft.iconIndex,
        weekdays: draft.weekdays,
      );
      final bool dueToday = draft.weekdays.contains(_controller.today.weekday);
      _showMessage(
        dueToday ? "Habit added to today's checklist." : 'Habit added.',
      );
    } else {
      _controller.updateHabit(
        id: habit.id,
        name: draft.name,
        iconIndex: draft.iconIndex,
        weekdays: draft.weekdays,
      );
      _showMessage('Habit updated.');
    }
  }

  Future<void> _confirmDelete(Habit habit) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    HapticFeedback.lightImpact();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete "${habit.name}"?'),
          content: const Text(
            'The habit and all of its check-ins will be removed from your tracker.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final RemovedHabit? removed = _controller.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    HapticFeedback.mediumImpact();
    _showMessage(
      '"${habit.name}" deleted',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          HapticFeedback.selectionClick();
          _controller.restoreHabit(removed);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          TodayPage(
            controller: _controller,
            onAddHabit: () => _openHabitEditor(),
          ),
          HabitsPage(
            controller: _controller,
            onAddHabit: () => _openHabitEditor(),
            onEditHabit: (Habit habit) => _openHabitEditor(habit: habit),
            onDeleteHabit: _confirmDelete,
          ),
          ProgressPage(
            controller: _controller,
            onCheckIn: _goToToday,
            onAddHabit: () => _openHabitEditor(),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectDestination,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
