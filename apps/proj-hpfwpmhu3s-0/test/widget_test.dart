import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('smoke: add, complete, delete and undo a task', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TasksApp());
    await tester.pumpAndSettle();

    expect(find.text('مهامي'), findsOneWidget);
    expect(find.text('لا توجد مهام بعد'), findsOneWidget);
    expect(
      find.widgetWithText(FloatingActionButton, 'مهمة جديدة'),
      findsOneWidget,
    );

    // Add a task through the bottom sheet.
    await tester.tap(find.widgetWithText(FloatingActionButton, 'مهمة جديدة'));
    await tester.pumpAndSettle();
    expect(find.text('مهمة جديدة'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'مراجعة البريد');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'إضافة'));
    await tester.pumpAndSettle();

    expect(find.text('مراجعة البريد'), findsOneWidget);
    expect(find.text('لا توجد مهام بعد'), findsNothing);
    expect(find.text('بقيت مهمة واحدة من 1'), findsOneWidget);

    // Mark it as done.
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    expect(find.text('أنجزت جميع المهام'), findsOneWidget);

    // Delete it, then bring it back with undo.
    await tester.tap(find.byTooltip('حذف المهمة'));
    await tester.pumpAndSettle();
    expect(find.text('مراجعة البريد'), findsNothing);
    expect(find.text('لا توجد مهام بعد'), findsOneWidget);

    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(find.text('مراجعة البريد'), findsOneWidget);
    expect(find.text('أنجزت جميع المهام'), findsOneWidget);

    // Second delete removes the task for good.
    await tester.tap(find.byTooltip('حذف المهمة'));
    await tester.pumpAndSettle();
    expect(find.text('مراجعة البريد'), findsNothing);
    expect(find.text('لا توجد مهام بعد'), findsOneWidget);

    // Let the floating snack bar time out so no timers stay pending.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
