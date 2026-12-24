import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('probe large phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(const SudanWeatherApp());
    await tester.pumpAndSettle();
    expect(find.text('تغيير المدينة'), findsOneWidget);

    await tester.tap(find.text('المدن'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchBar), findsOneWidget);

    await tester.tap(find.text('تصفية'));
    await tester.pumpAndSettle();
    expect(find.text('تصفية النتائج'), findsOneWidget);
    final sheetList = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('عرض النتائج'),
      300,
      scrollable: sheetList,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('عرض النتائج'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText), 'لا يوجد');
    await tester.pumpAndSettle();
    expect(find.text('لم نعثر على مدينة مطابقة'), findsOneWidget);
    await tester.ensureVisible(find.text('مسح الفلاتر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مسح الفلاتر'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('المفضلة'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(find.byTooltip('إزالة من المفضلة').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('إزالة من المفضلة').first);
    await tester.pumpAndSettle();
    expect(find.text('لا مدن مفضلة بعد'), findsOneWidget);

    await tester.tap(find.text('الرئيسية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تغيير المدينة'));
    await tester.pumpAndSettle();
    expect(find.text('اختر المدينة'), findsOneWidget);
    await tester.tap(find.text('بورتسودان').first);
    await tester.pumpAndSettle();
    expect(find.text('بورتسودان'), findsWidgets);

    await tester.tap(find.text('°م'));
    await tester.pumpAndSettle();
    expect(find.text('°ف'), findsOneWidget);
  });

  testWidgets('probe small phone and dark mode', (tester) async {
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

    await tester.pumpWidget(const SudanWeatherApp());
    await tester.pumpAndSettle();
    expect(find.text('تغيير المدينة'), findsOneWidget);

    await tester.tap(find.text('المدن'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchBar), findsOneWidget);

    await tester.ensureVisible(find.text('عاصفة رملية').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('عاصفة رملية').first);
    await tester.pumpAndSettle();
    expect(find.text('الأبيض'), findsOneWidget);

    await tester.tap(find.text('المفضلة'));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
