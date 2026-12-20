import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../widgets/habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'stats_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final HabitStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const List<String> _titles = <String>['Today', 'Habits', 'Stats'];

  int _selectedIndex = 0;

  void _openAddHabit() {
    showHabitEditor(context, store: widget.store);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (BuildContext context, Widget? child) {
        final bool hasHabits = widget.store.habitCount > 0;
        return Scaffold(
          appBar: AppBar(
            title: Text(_titles[_selectedIndex]),
            actions: <Widget>[
              if (_selectedIndex == 0 && hasHabits)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: FilledButton.icon(
                    onPressed: _openAddHabit,
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text('Add'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            top: false,
            bottom: false,
            child: IndexedStack(
              index: _selectedIndex,
              children: <Widget>[
                TodayScreen(
                  store: widget.store,
                  onAddHabit: _openAddHabit,
                ),
                HabitsScreen(
                  store: widget.store,
                  onAddHabit: _openAddHabit,
                ),
                StatsScreen(
                  store: widget.store,
                  onAddHabit: _openAddHabit,
                ),
              ],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              if (index == _selectedIndex) {
                return;
              }
              HapticFeedback.selectionClick();
              setState(() {
                _selectedIndex = index;
              });
            },
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.check_circle_outline_rounded),
                selectedIcon: Icon(Icons.check_circle_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.repeat_rounded),
                label: 'Habits',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_rounded),
                label: 'Stats',
              ),
            ],
          ),
        );
      },
    );
  }
}
