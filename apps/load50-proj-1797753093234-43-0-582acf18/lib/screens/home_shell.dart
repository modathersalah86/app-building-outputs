import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import 'habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final HabitStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openAddHabit() async {
    final draft = await showHabitEditor(context);
    if (!mounted || draft == null) return;
    widget.store.addHabit(name: draft.name, emoji: draft.emoji);
    HapticFeedback.mediumImpact();
    _showMessage('${draft.name} added to your checklist');
  }

  Future<void> _openEditHabit(Habit habit) async {
    final draft = await showHabitEditor(context, initial: habit);
    if (!mounted || draft == null) return;
    widget.store.updateHabit(
      id: habit.id,
      name: draft.name,
      emoji: draft.emoji,
    );
    HapticFeedback.selectionClick();
    _showMessage('${draft.name} updated');
  }

  Future<void> _confirmDeleteHabit(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '${habit.name} and its check-in history will be removed from this session.',
          ),
          actions: [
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
    if (!mounted || confirmed != true) return;
    final name = habit.name;
    widget.store.removeHabit(habit.id);
    HapticFeedback.mediumImpact();
    _showMessage('$name deleted');
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: [
              TodayScreen(store: store, onAddHabit: _openAddHabit),
              HabitsScreen(
                store: store,
                onAddHabit: _openAddHabit,
                onEditHabit: _openEditHabit,
                onDeleteHabit: _confirmDeleteHabit,
              ),
              ProgressScreen(
                store: store,
                onGoToToday: () => _select(0),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (index) {
              if (index != _index) {
                HapticFeedback.selectionClick();
              }
              _select(index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.checklist_rounded),
                label: 'Habits',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart_rounded),
                label: 'Progress',
              ),
            ],
          ),
        );
      },
    );
  }
}
