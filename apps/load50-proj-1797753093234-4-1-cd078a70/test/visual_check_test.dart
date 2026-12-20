import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_4_1/app.dart';
import 'package:load_4_1/state/habit_store.dart';

const String _fonts =
    '/opt/hostedtoolcache/flutter/stable-3.47.7-x64/flutter/bin/cache/artifacts/material_fonts';

Future<void> _loadFonts() async {
  final FontLoader roboto = FontLoader('Roboto');
  for (final String file in <String>[
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Black.ttf',
  ]) {
    final Uint8List bytes = File('$_fonts/$file').readAsBytesSync();
    roboto.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
  }
  await roboto.load();

  final FontLoader icons = FontLoader('MaterialIcons');
  final Uint8List iconBytes =
      File('$_fonts/MaterialIcons-Regular.otf').readAsBytesSync();
  icons.addFont(Future<ByteData>.value(ByteData.sublistView(iconBytes)));
  await icons.load();
}

Future<void> _prepare(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.platformDispatcher.textScaleFactorTestValue = 1.35;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('today light', (WidgetTester tester) async {
    await _prepare(tester);
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/today_light.png'),
    );
  });

  testWidgets('today dark', (WidgetTester tester) async {
    await _prepare(tester);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/today_dark.png'),
    );
  });

  testWidgets('habits light', (WidgetTester tester) async {
    await _prepare(tester);
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/habits_light.png'),
    );
  });

  testWidgets('stats light', (WidgetTester tester) async {
    await _prepare(tester);
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/stats_light.png'),
    );
  });

  testWidgets('add sheet light', (WidgetTester tester) async {
    await _prepare(tester);
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Overlay).first,
      matchesGoldenFile('goldens/add_sheet_light.png'),
    );
  });

  testWidgets('complete flow at 135 percent', (WidgetTester tester) async {
    await _prepare(tester);
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Morning walk'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Evening stretch'), findsOneWidget);
    await tester.tap(find.text('Evening stretch'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text('Day complete'), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New habit'));
    await tester.pumpAndSettle();
    expect(find.text('Add habit').hitTestable(), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Drink tea');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Drink tea'), findsOneWidget);

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Habit by habit'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Daily rhythm'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit, remove, undo and empty states', (
    WidgetTester tester,
  ) async {
    await _prepare(tester);
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Habit options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Morning walk'), findsNothing);
    expect(find.text('Morning walk removed'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Morning walk'), findsOneWidget);

    await tester.tap(find.text('Morning walk'));
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Morning stretch');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Morning stretch'), findsOneWidget);

    final HabitStore emptyStore = HabitStore.empty();
    addTearDown(emptyStore.dispose);
    await tester.pumpWidget(HabitTrackerApp(store: emptyStore));
    await tester.pumpAndSettle();
    expect(find.text('Start with one small habit'), findsOneWidget);
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text('Build your daily rhythm'), findsOneWidget);
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Progress takes a little time'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
