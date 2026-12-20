import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_3_0/screens/home_shell.dart';
import 'package:load_3_0/state/habit_store.dart';
import 'package:load_3_0/theme/app_theme.dart';

Future<HabitStore> pumpPreview(
  WidgetTester tester, {
  ThemeMode themeMode = ThemeMode.light,
  double textScale = 1.0,
  Size size = const Size(390, 844),
  bool partial = false,
  bool allDone = false,
  int tab = 0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final store = HabitStore();
  if (partial) {
    store.toggleCompletion(store.habits[0].id, store.today);
    store.toggleCompletion(store.habits[1].id, store.today);
  }
  if (allDone) {
    store.completeAll(store.today);
  }
  final light = AppTheme.light();
  final dark = AppTheme.dark();
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: light.copyWith(
        textTheme: light.textTheme.apply(
          fontFamily: 'Roboto',
          fontFamilyFallback: const <String>['Noto Color Emoji'],
        ),
      ),
      darkTheme: dark.copyWith(
        textTheme: dark.textTheme.apply(
          fontFamily: 'Roboto',
          fontFamilyFallback: const <String>['Noto Color Emoji'],
        ),
      ),
      themeMode: themeMode,
      home: HomeShell(store: store),
    ),
  );
  await tester.pumpAndSettle();
  if (tab == 1) {
    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
  } else if (tab == 2) {
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
  }
  return store;
}

Future<void> _loadPreviewFonts() async {
  const fontDir =
      '/opt/hostedtoolcache/flutter/stable-3.47.7-x64/flutter/bin/cache/artifacts/material_fonts';
  final loader = FontLoader('Roboto');
  for (final name in <String>[
    'Roboto-Regular',
    'Roboto-Medium',
    'Roboto-Bold',
    'Roboto-Black',
    'Roboto-Light',
  ]) {
    final bytes = File('$fontDir/$name.ttf').readAsBytesSync();
    loader.addFont(Future<ByteData>.value(ByteData.sublistView(Uint8List.fromList(bytes))));
  }
  final icons = File('$fontDir/MaterialIcons-Regular.otf').readAsBytesSync();
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future<ByteData>.value(ByteData.sublistView(Uint8List.fromList(icons))));
  await iconLoader.load();
  final emojiLoader = FontLoader('Noto Color Emoji');
  final emojiBytes = File('/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf').readAsBytesSync();
  emojiLoader.addFont(Future<ByteData>.value(ByteData.sublistView(Uint8List.fromList(emojiBytes))));
  await emojiLoader.load();
  await loader.load();
}

void main() {
  setUpAll(_loadPreviewFonts);

  testWidgets('today light', (tester) async {
    await pumpPreview(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/today_light.png'),
    );
  });

  testWidgets('today partial light', (tester) async {
    await pumpPreview(tester, partial: true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/today_partial_light.png'),
    );
  });

  testWidgets('today all done light', (tester) async {
    await pumpPreview(tester, allDone: true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/today_all_done_light.png'),
    );
  });

  testWidgets('today dark', (tester) async {
    await pumpPreview(tester, themeMode: ThemeMode.dark);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/today_dark.png'),
    );
  });

  testWidgets('habits light', (tester) async {
    await pumpPreview(tester, tab: 1);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/habits_light.png'),
    );
  });

  testWidgets('progress light', (tester) async {
    await pumpPreview(tester, tab: 2);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/progress_light.png'),
    );
  });

  testWidgets('today large text', (tester) async {
    await pumpPreview(tester, textScale: 1.35);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/today_large_text.png'),
    );
  });

  testWidgets('today narrow large text', (tester) async {
    await pumpPreview(
      tester,
      textScale: 1.35,
      size: const Size(320, 720),
      partial: true,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/today_narrow_large_text.png'),
    );
  });

  testWidgets('progress dark large text', (tester) async {
    await pumpPreview(
      tester,
      tab: 2,
      themeMode: ThemeMode.dark,
      textScale: 1.35,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/progress_dark_large_text.png'),
    );
  });

  testWidgets('habits dark large text', (tester) async {
    await pumpPreview(
      tester,
      tab: 1,
      themeMode: ThemeMode.dark,
      textScale: 1.35,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/habits_dark_large_text.png'),
    );
  });

  testWidgets('add sheet light', (tester) async {
    await pumpPreview(tester);
    await tester.tap(find.byTooltip('New habit'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/add_sheet_light.png'),
    );
  });

  testWidgets('add sheet large text', (tester) async {
    await pumpPreview(tester, textScale: 1.35, size: const Size(320, 720));
    await tester.tap(find.byTooltip('New habit'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/add_sheet_large_text.png'),
    );
  });
}
