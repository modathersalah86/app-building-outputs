import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes/main.dart';

void main() {
  testWidgets('shows the notes home with navigation and primary action', (
    tester,
  ) async {
    await tester.pumpWidget(const NotesApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('ملاحظات'), findsWidgets);
    expect(find.text('ملاحظة جديدة'), findsOneWidget);
    expect(find.byType(SearchBar), findsOneWidget);
  });
}
