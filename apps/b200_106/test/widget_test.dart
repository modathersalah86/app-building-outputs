import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_106/main.dart';

void main() {
  testWidgets('notes app shows the list and add controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('New note'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsWidgets);
    expect(find.text('No notes yet'), findsOneWidget);
  });
}
