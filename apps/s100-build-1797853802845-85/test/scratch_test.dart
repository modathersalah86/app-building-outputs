import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_85/main.dart';
import 'package:stress_85/widgets/habit_card.dart';

void main() {
  testWidgets('add a habit through the sheet', (tester) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(const Stress85App());
    await tester.pumpAndSettle();

    final newHabit = find.widgetWithText(FilledButton, 'New habit');
    expect(newHabit, findsOneWidget);
    await tester.ensureVisible(newHabit);
    await tester.pumpAndSettle();
    await tester.tap(newHabit);
    await tester.pumpAndSettle();

    expect(find.text('Create a habit'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Stretch for 2 minutes');
    await tester.tap(find.widgetWithText(FilledButton, 'Add habit'));
    await tester.pumpAndSettle();

    expect(find.text('Stretch for 2 minutes'), findsWidgets);
    expect(find.byType(HabitCard), findsNWidgets(4));
  });

  testWidgets('delete a habit and undo', (tester) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(const Stress85App());
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Habits')));
    await tester.pumpAndSettle();

    final menus = find.byType(PopupMenuButton<String>);
    expect(menus, findsNWidgets(3));
    await tester.tap(menus.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete habit'));
    await tester.pumpAndSettle();

    expect(find.byType(HabitCard), findsNWidgets(2));
    expect(find.textContaining('removed'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.byType(HabitCard), findsNWidgets(3));
  });

  testWidgets('dark mode tabs at 135% on a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      tester.platformDispatcher.clearPlatformBrightnessTestValue();
    });
    await tester.pumpWidget(const Stress85App());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final label in ['Habits', 'Progress', 'Today']) {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'tab $label');
    }
  });
}
