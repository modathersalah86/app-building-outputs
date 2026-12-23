import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sea_poetry/main.dart';

void main() {
  testWidgets('seascape and poem render, and next verse works', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const SeaPoetryApp());
    await tester.pumpAndSettle();

    expect(find.text('شعر البحر'), findsOneWidget);
    expect(find.byType(Seascape), findsOneWidget);
    expect(find.textContaining('علي محمود طه'), findsOneWidget);
    expect(find.textContaining('يَا عَرُوسَ الْبَحْرِ'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'التالي'));
    await tester.pumpAndSettle();

    expect(find.textContaining('حافظ إبراهيم'), findsOneWidget);
    expect(find.textContaining('أَنَا الْبَحْرُ'), findsOneWidget);
  });
}
