import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('يعرض الرئيسية ويفتح قسم كلمات متواضعة', (tester) async {
    await tester.pumpWidget(const KokachanApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('كلمة اليوم'), findsOneWidget);

    final navigationBar =
        tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navigationBar.destinations.length, 4);

    await tester.tap(find.byIcon(Icons.auto_stories_outlined));
    await tester.pumpAndSettle();

    expect(find.text('كلمات متواضعة'), findsWidgets);
    expect(find.text('الكل'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
