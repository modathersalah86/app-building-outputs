import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_29/main.dart';
import 'package:load_test_29/models/habit.dart';
import 'package:load_test_29/screens/habits_page.dart';
import 'package:load_test_29/screens/progress_page.dart';
import 'package:load_test_29/screens/today_page.dart';
import 'package:load_test_29/state/habit_tracker_controller.dart';
import 'package:load_test_29/widgets/habit_editor_sheet.dart';

void main() {
  group('HabitTrackerController', () {
    test('derives deterministic daily and weekly numbers from sample data', () {
      final DateTime now = DateTime(2026, 3, 18, 9, 30); // Wednesday
      final HabitTrackerController controller = HabitTrackerController(
        now: () => now,
      );
      addTearDown(controller.dispose);

      expect(controller.today, DateTime(2026, 3, 18));
      expect(controller.habits, hasLength(4));
      expect(controller.todayScheduledCount, 4);
      expect(controller.todayCompletedCount, 1);
      expect(controller.allTodayDone, isFalse);

      final Habit water = controller.habits[0];
      final Habit read = controller.habits[1];
      final Habit walk = controller.habits[3];
      expect(controller.currentStreak(water), 14);
      expect(controller.bestStreak(water), 14);
      expect(controller.currentStreak(read), 6);
      expect(controller.currentStreak(walk), 5);
      expect(controller.bestStreakOverall, 14);
      expect(controller.weeklyScheduled, 25);
      expect(controller.weeklyCompleted, 22);
      expect(controller.weeklyRate, closeTo(22 / 25, 0.0001));
      expect(controller.weeklyDays, hasLength(7));

      // Toggling today's check-in updates every derived value immediately.
      expect(controller.toggleCompletion(read.id), isTrue);
      expect(controller.todayCompletedCount, 2);
      final Habit readAfterCheckIn = controller.habits.firstWhere(
        (Habit habit) => habit.id == read.id,
      );
      expect(controller.currentStreak(readAfterCheckIn), 7);
      expect(controller.weeklyCompleted, 23);
      expect(controller.toggleCompletion(read.id), isFalse);
      expect(controller.todayCompletedCount, 1);

      // Completing every habit scheduled today flips the all-done flag.
      for (final Habit habit in controller.todayHabits) {
        if (!habit.isCompletedOn(controller.today)) {
          controller.toggleCompletion(habit.id);
        }
      }
      expect(controller.allTodayDone, isTrue);
      expect(controller.todayCompletedCount, 4);
    });

    test('adds, edits, removes, and restores habits', () {
      final DateTime now = DateTime(2026, 3, 18, 9, 30); // Wednesday
      final HabitTrackerController controller = HabitTrackerController(
        now: () => now,
      );
      addTearDown(controller.dispose);

      final Habit added = controller.addHabit(
        name: '  Meditate  ',
        iconIndex: 5,
        weekdays: <int>{1, 3, 5},
      );
      expect(added.name, 'Meditate');
      expect(added.createdAt, DateTime(2026, 3, 18));
      expect(added.scheduleLabel, 'Mon, Wed, Fri');
      expect(controller.todayHabits.contains(added), isTrue);
      expect(controller.toggleCompletion(added.id), isTrue);
      final Habit addedAfterCheckIn = controller.habits.firstWhere(
        (Habit habit) => habit.id == added.id,
      );
      expect(controller.currentStreak(addedAfterCheckIn), 1);
      expect(controller.weeklyFor(addedAfterCheckIn).completed, 1);
      expect(controller.weeklyFor(addedAfterCheckIn).scheduled, 1);
      expect(controller.weeklyFor(addedAfterCheckIn).percent, 100);

      expect(
        controller.updateHabit(
          id: added.id,
          name: 'Journal',
          iconIndex: 7,
          weekdays: <int>{6, 7},
        ),
        isTrue,
      );
      final Habit edited = controller.habits.firstWhere(
        (Habit habit) => habit.id == added.id,
      );
      expect(edited.name, 'Journal');
      expect(edited.scheduleLabel, 'Weekends');
      expect(edited.completions, addedAfterCheckIn.completions);
      expect(
          controller.todayHabits.any((Habit h) => h.id == edited.id), isFalse);

      final RemovedHabit? removed = controller.removeHabit(edited.id);
      expect(removed, isNotNull);
      expect(controller.habits.any((Habit h) => h.id == edited.id), isFalse);
      controller.restoreHabit(removed!);
      expect(controller.habits.any((Habit h) => h.id == edited.id), isTrue);
      expect(controller.habits[removed.index].id, edited.id);

      final Habit weekend = controller.addHabit(
        name: 'Long walk',
        iconIndex: 2,
        weekdays: <int>{6, 7},
      );
      expect(controller.todayHabits.contains(weekend), isFalse);
      expect(controller.weeklyFor(weekend).scheduled, 0);
      expect(controller.weeklyFor(weekend).percent, 0);
      expect(controller.currentStreak(weekend), 0);
    });

    test('starts empty when sample data is disabled', () {
      final HabitTrackerController controller = HabitTrackerController(
        now: () => DateTime(2026, 3, 18),
        seed: false,
      );
      addTearDown(controller.dispose);

      expect(controller.habits, isEmpty);
      expect(controller.todayScheduledCount, 0);
      expect(controller.allTodayDone, isFalse);
      expect(controller.weeklyRate, 0);
      expect(controller.bestStreakOverall, 0);
      expect(controller.totalCheckIns, 0);
    });
  });

  testWidgets('smoke test: renders the daily checklist and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LoadTest29App());
    await tester.pumpAndSettle();

    final Finder today = find.byType(TodayPage);
    final Finder nav = find.byType(NavigationBar);

    expect(nav, findsOneWidget);
    expect(find.byType(TodayPage), findsOneWidget);
    expect(
      find.descendant(of: today, matching: find.text("Today's checklist")),
      findsOneWidget,
    );
    expect(
      find.descendant(of: today, matching: find.text('Drink water')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: today,
        matching: find.textContaining(RegExp(r'^\d+ of \d+ done$')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: nav, matching: find.text('Today')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: nav, matching: find.text('Habits')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: nav, matching: find.text('Progress')),
      findsOneWidget,
    );
  });

  testWidgets('checking off a habit updates the checklist and progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LoadTest29App());
    await tester.pumpAndSettle();

    final Finder today = find.byType(TodayPage);
    final Finder readRow = find
        .ancestor(
          of: find.descendant(of: today, matching: find.text('Read 10 pages')),
          matching: find.byType(InkWell),
        )
        .first;

    expect(
      find.descendant(of: readRow, matching: find.byIcon(Icons.add_rounded)),
      findsOneWidget,
    );

    await tester.tap(readRow);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: readRow, matching: find.byIcon(Icons.check_rounded)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: readRow, matching: find.text('Done today')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: today,
        matching: find.textContaining(RegExp(r'^2 of \d+ done$')),
      ),
      findsOneWidget,
    );

    // Tapping again clears the check-in.
    await tester.tap(readRow);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: readRow, matching: find.byIcon(Icons.add_rounded)),
      findsOneWidget,
    );
  });

  testWidgets('switches between Today, Habits, and Progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LoadTest29App());
    await tester.pumpAndSettle();

    final Finder nav = find.byType(NavigationBar);
    int? visibleTab() =>
        tester.widget<IndexedStack>(find.byType(IndexedStack)).index;

    expect(visibleTab(), 0);

    await tester.tap(find.descendant(of: nav, matching: find.text('Habits')));
    await tester.pumpAndSettle();
    expect(visibleTab(), 1);

    final Finder habits = find.byType(HabitsPage);
    expect(
      find.descendant(
        of: habits,
        matching: find.text('4 habits in your routine'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: habits, matching: find.text('New habit')),
      findsOneWidget,
    );

    await tester.tap(find.descendant(of: nav, matching: find.text('Progress')));
    await tester.pumpAndSettle();
    expect(visibleTab(), 2);

    final Finder progress = find.byType(ProgressPage);
    expect(
      find.descendant(of: progress, matching: find.text('Weekly rate')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: progress, matching: find.text('Daily breakdown')),
      findsOneWidget,
    );
    // The per-habit section sits below the fold and builds once scrolled to.
    final Finder progressScroll = find.descendant(
      of: progress,
      matching: find.byType(CustomScrollView),
    );
    await tester.drag(progressScroll, const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: progress, matching: find.text('Habit by habit')),
      findsOneWidget,
    );
    await tester.drag(progressScroll, const Offset(0, 400));
    await tester.pumpAndSettle();

    // The Progress primary action leads back to the daily checklist.
    await tester.tap(
      find.descendant(of: progress, matching: find.text('Check in')),
    );
    await tester.pumpAndSettle();
    expect(visibleTab(), 0);
  });

  testWidgets('creates a new habit from the editor sheet', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const LoadTest29App());
    await tester.pumpAndSettle();

    final Finder today = find.byType(TodayPage);
    await tester.tap(
      find.descendant(of: today, matching: find.text('Add habit')),
    );
    await tester.pumpAndSettle();

    final Finder sheet = find.byType(HabitEditorSheet);
    expect(sheet, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text('New habit')),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField), 'Meditate');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Breathe'));
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: sheet,
        matching: find.widgetWithText(FilledButton, 'Add habit'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HabitEditorSheet), findsNothing);
    expect(find.textContaining("today's checklist"), findsOneWidget);

    // The new habit is appended after the seeded rows, so scroll to it.
    await tester.drag(
      find.descendant(of: today, matching: find.byType(CustomScrollView)),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: today, matching: find.text('Meditate')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: today, matching: find.byIcon(Icons.spa_outlined)),
      findsOneWidget,
    );
  });

  testWidgets('shows the empty state and validates the habit form', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(2400, 3600); // 800 x 1200 logical
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final DateTime now = DateTime(2026, 3, 18, 9, 30);
    final HabitTrackerController controller = HabitTrackerController(
      now: () => now,
      seed: false,
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: TodayPage(controller: controller, onAddHabit: () {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('A fresh start'), findsOneWidget);
    expect(find.text('Create a habit'), findsOneWidget);
    // No app bar action while the empty state owns the primary action.
    expect(find.text('Add habit'), findsNothing);

    controller.addHabit(
      name: 'Stretch',
      iconIndex: 3,
      weekdays: <int>{DateTime.saturday, DateTime.sunday},
    );
    await tester.pumpAndSettle();
    // On a Wednesday this habit is not scheduled, so Today stays calm.
    expect(find.text('A free day'), findsOneWidget);
    expect(find.text('Add habit'), findsOneWidget);
    expect(find.text('Stretch'), findsNothing);

    // The editor rejects an empty name and an empty weekday selection.
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: const Scaffold(body: HabitEditorSheet()),
      ),
    );
    await tester.pumpAndSettle();

    // Saving with an empty name reports the name error first.
    await tester.tap(find.widgetWithText(FilledButton, 'Add habit'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name for this habit'), findsOneWidget);
    expect(find.text('Pick at least one day of the week.'), findsNothing);

    // A valid name with no weekdays selected is rejected on the weekday row.
    await tester.enterText(find.byType(TextFormField), 'Stretch');
    for (final String day in kWeekdayShort) {
      await tester.tap(find.widgetWithText(FilterChip, day));
      await tester.pump();
    }
    await tester.tap(find.widgetWithText(FilledButton, 'Add habit'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name for this habit'), findsNothing);
    expect(find.text('Pick at least one day of the week.'), findsOneWidget);
    expect(find.byType(HabitEditorSheet), findsOneWidget);
  });

  testWidgets('renders in dark mode with Material 3 enabled', (
    WidgetTester tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const LoadTest29App());
    await tester.pumpAndSettle();

    final BuildContext context = tester.element(find.byType(TodayPage));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(Theme.of(context).useMaterial3, isTrue);
    expect(find.text("Today's checklist"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stays readable at 135% text scale on a narrow phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(960, 1704); // 320 x 568 logical
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const LoadTest29App());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final Finder nav = find.byType(NavigationBar);

    await tester.tap(find.descendant(of: nav, matching: find.text('Habits')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.descendant(of: nav, matching: find.text('Progress')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Scroll the Progress page so every card is laid out at the larger scale.
    await tester.drag(
      find.descendant(
        of: find.byType(ProgressPage),
        matching: find.byType(CustomScrollView),
      ),
      const Offset(0, -700),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.descendant(of: nav, matching: find.text('Today')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(TodayPage),
        matching: find.text('Add habit'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(HabitEditorSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
