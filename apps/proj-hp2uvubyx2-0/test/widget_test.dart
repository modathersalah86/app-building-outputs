import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_notes/app.dart';
import 'package:simple_notes/data/note_store.dart';

void main() {
  testWidgets('shows the notes home with an empty state', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(SimpleNotesApp(store: NoteStore()));
    await tester.pumpAndSettle();

    expect(find.text('Simple Notes'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
  });
}
