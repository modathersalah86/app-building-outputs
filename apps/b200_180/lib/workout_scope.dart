import 'package:flutter/widgets.dart';

import 'workout_store.dart';

class WorkoutScope extends InheritedNotifier<WorkoutStore> {
  const WorkoutScope({
    super.key,
    required WorkoutStore store,
    required super.child,
  }) : super(notifier: store);

  static WorkoutStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<WorkoutScope>();
    assert(scope != null, 'No WorkoutScope found in context.');
    return scope!.notifier!;
  }
}
