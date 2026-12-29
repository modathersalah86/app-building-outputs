import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';
import 'package:flutter_app/store.dart';

void main() {
  testWidgets('shows the first-run registration screen for Mitsuki Store', (
    tester,
  ) async {
    await tester.pumpWidget(MitsukiApp(store: AppStore()));
    await tester.pumpAndSettle();

    expect(find.text('ميتسوكي ستور'), findsWidgets);
    expect(find.text('إنشاء حسابك الجديد'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'إنشاء الحساب'),
      findsOneWidget,
    );
  });
}
