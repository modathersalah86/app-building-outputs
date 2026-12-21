import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/habits_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/today_screen.dart';
import 'state/habit_store.dart';
import 'theme.dart';
import 'widgets/habit_editor_sheet.dart';

void main() {
  runApp(const Stress4App());
}

class Stress4App extends StatefulWidget {
  const Stress4App({super.key});

  @override
  State<Stress4App> createState() => _Stress4AppState();
}

class _Stress4AppState extends State<Stress4App> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 4',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final HabitStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  void _openAddHabit() {
    showHabitEditor(context, widget.store);
  }

  void _goToToday() {
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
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
          ProgressScreen(
            store: widget.store,
            onGoToToday: _goToToday,
            onAddHabit: _openAddHabit,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.loop_outlined),
            selectedIcon: Icon(Icons.loop_rounded),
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
