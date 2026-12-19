import 'package:flutter/material.dart';

import 'app.dart';
import 'state/habit_store.dart';

void main() {
  runApp(HabitApp(store: HabitStore.seeded()));
}
