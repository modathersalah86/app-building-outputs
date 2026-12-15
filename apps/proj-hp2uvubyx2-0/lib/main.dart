import 'package:flutter/material.dart';

import 'app.dart';
import 'data/note_store.dart';

void main() {
  runApp(SimpleNotesApp(store: NoteStore()));
}
