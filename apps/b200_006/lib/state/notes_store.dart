import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void add(String title, String body) {
    final now = DateTime.now();
    _notes.insert(
      0,
      Note(
        id: now.microsecondsSinceEpoch.toString(),
        title: title,
        body: body,
        createdAt: now,
      ),
    );
    notifyListeners();
  }

  void update(String id, String title, String body) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;
    _notes[index]
      ..title = title
      ..body = body;
    notifyListeners();
  }

  void remove(String id) {
    _notes.removeWhere((note) => note.id == id);
    notifyListeners();
  }

  void restore(Note note) {
    _notes.insert(0, note);
    notifyListeners();
  }
}
