import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_006/main.dart';

void main() {
  testWidgets('notes list screen renders with empty state and add button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('My Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
