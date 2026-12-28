import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../screens/note_editor_screen.dart';
import '../state/notes_store.dart';

Future<void> openNoteEditor(BuildContext context, {Note? note}) async {
  final saved = await Navigator.of(context).push<bool>(
    MaterialPageRoute(builder: (_) => NoteEditorScreen(note: note)),
  );
  if (saved == true && context.mounted) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          note == null ? 'تمت إضافة الملاحظة' : 'تم تحديث الملاحظة',
        ),
      ),
    );
  }
}

void deleteNoteWithUndo(BuildContext context, Note note) {
  final store = NotesScope.of(context);
  final removed = store.removeNote(note.id);
  if (removed == null) return;

  HapticFeedback.mediumImpact();
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: const Text('تم حذف الملاحظة'),
      action: SnackBarAction(
        label: 'تراجع',
        onPressed: () => store.restoreNote(removed),
      ),
    ),
  );
}
