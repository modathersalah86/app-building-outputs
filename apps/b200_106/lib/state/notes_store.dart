import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];
  int _nextId = 1;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void addNote({required String title, required String body}) {
    _notes.insert(
      0,
      Note(
        id: _nextId++,
        title: title.trim(),
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateNote(
    Note note, {
    required String title,
    required String body,
  }) {
    final int index = _notes.indexWhere((Note item) => item.id == note.id);
    if (index == -1) {
      return;
    }
    _notes[index] = Note(
      id: note.id,
      title: title.trim(),
      body: body.trim(),
      createdAt: note.createdAt,
    );
    notifyListeners();
  }

  void deleteNote(Note note) {
    final int removed = _notes.length;
    _notes.removeWhere((Note item) => item.id == note.id);
    if (_notes.length != removed) {
      notifyListeners();
    }
  }
}
