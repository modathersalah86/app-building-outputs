import 'package:flutter/material.dart';

import '../utils.dart';
import '../widgets/add_exercise_sheet.dart';
import '../workout_scope.dart';
import '../workout_store.dart';
import 'history_tab.dart';
import 'train_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  void _onWorkoutFinished() {
    setState(() => _tab = 1);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Workout saved to history.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final WorkoutStore store = WorkoutScope.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final String subtitle = _tab == 0
        ? formatDate(store.current.startedAt)
        : store.history.isEmpty
            ? 'No finished workouts yet'
            : '${store.history.length} finished '
                '${plural(store.history.length, 'workout')}';

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'Bound',
              style: text.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              subtitle,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: <Widget>[
          if (_tab == 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton.filledTonal(
                tooltip: 'Add exercise',
                onPressed: () => showAddExerciseSheet(context),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: <Widget>[
          TrainTab(onWorkoutFinished: _onWorkoutFinished),
          HistoryTab(
            onStartWorkout: () => setState(() => _tab = 0),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (int index) => setState(() => _tab = index),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center_rounded),
            label: 'Train',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'History',
          ),
        ],
      ),
    );
  }
}
