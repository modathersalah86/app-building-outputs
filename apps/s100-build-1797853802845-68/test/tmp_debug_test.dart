import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_68/main.dart';

void main() {
  testWidgets('debug 320 sequence', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    void check(String label) {
      final error = tester.takeException();
      if (error != null) {
        debugDumpRenderTree();
        fail('STEP $label: $error');
      }
    }

    await tester.pumpWidget(const Stress68App());
    await tester.pumpAndSettle();
    check('initial');

    final todayScroll = find.descendant(
      of: find.byKey(const Key('today-screen')),
      matching: find.byType(Scrollable),
    );
    final oldOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      // ignore: avoid_print
      print('CAPTURED ERROR: $details');
      oldOnError?.call(details);
    };
    await tester.scrollUntilVisible(find.text('Add a habit'), 200, scrollable: todayScroll);
    await tester.pumpAndSettle();
    FlutterError.onError = oldOnError;
    check('today bottom');

    await tester.tap(find.text('Add a habit'));
    await tester.pumpAndSettle();
    check('sheet open');

    await tester.enterText(find.byType(TextField), 'Stretch for five minutes');
    await tester.pumpAndSettle();
    check('sheet entered');

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Add habit'));
    await tester.pumpAndSettle();
    check('sheet scrolled');

    await tester.tap(find.widgetWithText(FilledButton, 'Add habit'));
    await tester.pumpAndSettle();
    check('sheet saved');

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    check('habits tab');

    final habitsScroll = find.descendant(
      of: find.byKey(const Key('habits-screen')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(find.text('New habit'), 200, scrollable: habitsScroll);
    await tester.pumpAndSettle();
    check('habits bottom');

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    check('progress tab');

    final progressScroll = find.descendant(
      of: find.byKey(const Key('progress-screen')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(find.text('Add a habit'), 200, scrollable: progressScroll);
    await tester.pumpAndSettle();
    check('progress mid');

    await tester.scrollUntilVisible(find.text('Add a habit'), 400, scrollable: progressScroll);
    await tester.pumpAndSettle();
    check('progress bottom');
  });
}
