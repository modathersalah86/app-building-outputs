import 'package:flutter/widgets.dart';

import '../models/note.dart';
import '../utils/formatters.dart';

class NotesStore extends ChangeNotifier {
  NotesStore({List<Note>? initialNotes})
      : _notes = List<Note>.of(initialNotes ?? Note.samples());

  final List<Note> _notes;
  String _query = '';
  NoteTag? _tagFilter;
  int _idCounter = 0;

  String get query => _query;
  NoteTag? get tagFilter => _tagFilter;
  bool get hasNotes => _notes.isNotEmpty;
  bool get hasActiveFilters => _query.trim().isNotEmpty || _tagFilter != null;

  List<Note> get notes {
    final sorted = List<Note>.of(_notes)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List<Note>.unmodifiable(sorted);
  }

  List<Note> get filteredNotes {
    final normalizedQuery = normalizeForSearch(_query);
    return notes.where((note) {
      if (_tagFilter != null && note.tag != _tagFilter) return false;
      if (normalizedQuery.isEmpty) return true;
      final haystack = normalizeForSearch(
        '${note.title} ${note.body} ${note.tag.label}',
      );
      return haystack.contains(normalizedQuery);
    }).toList(growable: false);
  }

  List<Note> get favoriteNotes =>
      notes.where((note) => note.isFavorite).toList(growable: false);

  List<Note> notesForTag(NoteTag tag) =>
      notes.where((note) => note.tag == tag).toList(growable: false);

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setTagFilter(NoteTag? tag) {
    if (_tagFilter == tag) return;
    _tagFilter = tag;
    notifyListeners();
  }

  void focusTag(NoteTag tag) {
    _query = '';
    _tagFilter = tag;
    notifyListeners();
  }

  void clearFilters() {
    if (!hasActiveFilters) return;
    _query = '';
    _tagFilter = null;
    notifyListeners();
  }

  Note addNote({
    required String title,
    required String body,
    required NoteTag tag,
    bool isFavorite = false,
  }) {
    final now = DateTime.now();
    final note = Note(
      id: 'note-${now.microsecondsSinceEpoch}-${_idCounter++}',
      title: title,
      body: body,
      tag: tag,
      createdAt: now,
      updatedAt: now,
      isFavorite: isFavorite,
    );
    _notes.add(note);
    notifyListeners();
    return note;
  }

  void updateNote(Note updated) {
    final index = _notes.indexWhere((note) => note.id == updated.id);
    if (index == -1) return;
    _notes[index] = updated.copyWith(updatedAt: DateTime.now());
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return;
    _notes[index] = _notes[index].copyWith(
      isFavorite: !_notes[index].isFavorite,
    );
    notifyListeners();
  }

  Note? removeNote(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return null;
    final removed = _notes.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreNote(Note note) {
    if (_notes.any((existing) => existing.id == note.id)) return;
    _notes.add(note);
    notifyListeners();
  }
}

class NotesScope extends InheritedNotifier<NotesStore> {
  const NotesScope({
    super.key,
    required NotesStore store,
    required super.child,
  }) : super(notifier: store);

  static NotesStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<NotesScope>();
    assert(scope != null, 'No NotesScope found above this context.');
    return scope!.notifier!;
  }

  static NotesStore read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<NotesScope>();
    assert(scope != null, 'No NotesScope found above this context.');
    return scope!.notifier!;
  }
}
