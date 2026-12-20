import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_tracker_controller.dart';
import 'habits_page.dart';
import 'progress_page.dart';
import 'today_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final HabitTrackerController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: <Widget>[
              TodayPage(controller: widget.controller),
              HabitsPage(controller: widget.controller),
              ProgressPage(controller: widget.controller),
            ],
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
                icon: Icon(Icons.checklist),
                selectedIcon: Icon(Icons.checklist_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.track_changes),
                selectedIcon: Icon(Icons.track_changes_rounded),
                label: 'Habits',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights),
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
