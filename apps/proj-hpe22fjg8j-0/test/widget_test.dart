import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gametopup_sudan/main.dart';

void main() {
  testWidgets('storefront shows games, balance and navigation', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const GameTopUpApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('GameTopUp Sudan'), findsOneWidget);
    expect(find.text('فري فاير'), findsOneWidget);
    expect(find.text('اختر لعبتك'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -360));
    await tester.pumpAndSettle();
    expect(find.text('ببجي موبايل'), findsOneWidget);
  });
}
