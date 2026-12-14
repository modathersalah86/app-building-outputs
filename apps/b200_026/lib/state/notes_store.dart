import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  NotesStore();

  NotesStore.seeded() {
    _notes.addAll(<Note>[
      Note(
        id: 'seed-1',
        title: 'Welcome to Notes',
        body: 'Tap + to create a note. Tap a note to preview it, or swipe it away to delete.',
        createdAt: DateTime.now().subtract(const Duration(minutes: 4)),
      ),
      Note(
        id: 'seed-2',
        title: 'Shopping list',
        body: 'Milk, eggs, coffee beans, and something nice for the weekend.',
        createdAt: DateTime.now().subtract(const Duration(hours: 27)),
      ),
    ]);
  }

  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  int get count => _notes.length;

  void add({required String title, required String body}) {
    _notes.insert(
      0,
      Note(
        id: 'note-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        body: body,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  int remove(Note note) {
    final index = _notes.indexOf(note);
    if (index == -1) {
      return -1;
    }
    _notes.removeAt(index);
    notifyListeners();
    return index;
  }

  void restore(Note note, int index) {
    final safeIndex = index.clamp(0, _notes.length).toInt();
    _notes.insert(safeIndex, note);
    notifyListeners();
  }
}
