import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HabitShell extends StatefulWidget {
  const HabitShell({super.key});

  @override
  State<HabitShell> createState() => _HabitShellState();
}

class _HabitShellState extends State<HabitShell> {
  final HabitStore _store = HabitStore();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  void _selectDestination(int index) {
    if (index == _selectedIndex) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: <Widget>[
              TodayScreen(store: _store),
              HabitsScreen(store: _store),
              ProgressScreen(
                store: _store,
                onGoToday: () => _selectDestination(0),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectDestination,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.checklist_rounded),
                selectedIcon: Icon(Icons.checklist_rtl_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.spa_outlined),
                selectedIcon: Icon(Icons.spa_rounded),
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
      },
    );
  }
}
