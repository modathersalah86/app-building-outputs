import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

enum NoteSection { notes, pinned, trash }

class NoteStore extends ChangeNotifier {
  static const String _storageKey = 'simple_notes.notes.v1';

  final List<Note> _notes = <Note>[];
  Future<void>? _loadFuture;
  int _sequence = 0;

  bool _isLoading = true;
  String? _loadError;

  bool get isLoading => _isLoading;
  String? get loadError => _loadError;
  bool get hasTrashedNotes => _notes.any((note) => note.trashed);
  List<Note> get allNotes => List<Note>.unmodifiable(_notes);

  Note? noteById(String id) {
    for (final note in _notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  void loadIfNeeded() {
    if (_loadFuture == null) {
      _loadFuture = load();
    }
  }

  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      _notes.clear();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final entry in decoded) {
            if (entry is Map<String, dynamic>) {
              _notes.add(Note.fromJson(entry));
            }
          }
        }
      }
    } catch (_) {
      _loadError = 'Your notes could not be loaded from this device.';
      _loadFuture = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Note> visibleNotes(NoteSection section, {String query = ''}) {
    final notes = _notes.where((note) {
      final inSection = switch (section) {
        NoteSection.notes => !note.trashed,
        NoteSection.pinned => !note.trashed && note.pinned,
        NoteSection.trash => note.trashed,
      };
      return inSection && note.matches(query);
    }).toList();

    notes.sort((a, b) {
      if (section != NoteSection.trash && a.pinned != b.pinned) {
        return a.pinned ? -1 : 1;
      }
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return notes;
  }

  Future<bool> addNote({
    required String title,
    required String body,
    bool pinned = false,
  }) async {
    final now = DateTime.now();
    _notes.add(
      Note(
        id: '${now.microsecondsSinceEpoch}-${_sequence++}',
        title: title,
        body: body,
        createdAt: now,
        updatedAt: now,
        pinned: pinned,
      ),
    );
    notifyListeners();
    return _persist();
  }

  Future<bool> updateNote(
    String id, {
    required String title,
    required String body,
    required bool pinned,
  }) async {
    final note = noteById(id);
    if (note == null) return false;
    note
      ..title = title
      ..body = body
      ..pinned = pinned
      ..updatedAt = DateTime.now();
    notifyListeners();
    return _persist();
  }

  Future<bool> setPinned(String id, bool pinned) async {
    final note = noteById(id);
    if (note == null) return false;
    note.pinned = pinned;
    notifyListeners();
    return _persist();
  }

  Future<bool> moveToTrash(String id) async {
    final note = noteById(id);
    if (note == null) return false;
    note
      ..trashed = true
      ..updatedAt = DateTime.now();
    notifyListeners();
    return _persist();
  }

  Future<bool> restore(String id) async {
    final note = noteById(id);
    if (note == null) return false;
    note.trashed = false;
    notifyListeners();
    return _persist();
  }

  Future<bool> deleteForever(String id) async {
    final before = _notes.length;
    _notes.removeWhere((note) => note.id == id);
    if (_notes.length == before) return false;
    notifyListeners();
    return _persist();
  }

  Future<bool> emptyTrash() async {
    if (!_notes.any((note) => note.trashed)) return true;
    _notes.removeWhere((note) => note.trashed);
    notifyListeners();
    return _persist();
  }

  Future<bool> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode(
        _notes.map((note) => note.toJson()).toList(growable: false),
      );
      return await prefs.setString(_storageKey, payload);
    } catch (_) {
      return false;
    }
  }
}
