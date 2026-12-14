import 'package:flutter/material.dart';

import '../models/note.dart';
import 'add_note_screen.dart';

enum _NoteAction { pin, delete }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Note> _notes = <Note>[];

  List<Note> get _orderedNotes {
    final List<Note> ordered = List<Note>.of(_notes);
    ordered.sort((Note a, Note b) {
      if (a.pinned != b.pinned) {
        return a.pinned ? -1 : 1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });
    return ordered;
  }

  Future<void> _addNote() async {
    final Note? note = await Navigator.of(context).push<Note>(
      MaterialPageRoute<Note>(
        builder: (BuildContext context) => const AddNoteScreen(),
      ),
    );
    if (note == null || !mounted) {
      return;
    }
    setState(() {
      _notes.add(note);
    });
  }

  void _togglePin(Note note) {
    setState(() {
      final int index = _notes.indexWhere((Note item) => item.id == note.id);
      if (index != -1) {
        _notes[index] = note.copyWith(pinned: !note.pinned);
      }
    });
  }

  void _deleteNote(Note note) {
    setState(() {
      _notes.removeWhere((Note item) => item.id == note.id);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted “${note.title}”'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              setState(() {
                _notes.add(note);
              });
            },
          ),
        ),
      );
  }

  void _showNote(Note note) {
    final ThemeData theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        note.title,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: note.pinned ? 'Unpin note' : 'Pin note',
                      onPressed: () {
                        Navigator.of(context).pop();
                        _togglePin(note);
                      },
                      icon: Icon(
                        note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete note',
                      onPressed: () {
                        Navigator.of(context).pop();
                        _deleteNote(note);
                      },
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDate(note.createdAt),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: SingleChildScrollView(
                    child: Text(
                      note.body.isEmpty ? 'No additional text.' : note.body,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime value) {
    final DateTime date = value.toLocal();
    final DateTime now = DateTime.now();
    final String time =
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today at $time';
    }
    final DateTime yesterday = now.subtract(const Duration(days: 1));
    if (date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day) {
      return 'Yesterday at $time';
    }
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')} at $time';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final List<Note> notes = _orderedNotes;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        centerTitle: false,
      ),
      body: notes.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.note_add_outlined,
                      size: 72,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text('No notes yet', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Tap the + button to write your first note.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              itemCount: notes.length,
              separatorBuilder: (BuildContext context, int index) =>
                  const SizedBox(height: 8),
              itemBuilder: (BuildContext context, int index) {
                final Note note = notes[index];
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    onTap: () => _showNote(note),
                    leading: Icon(
                      note.pinned
                          ? Icons.push_pin
                          : Icons.sticky_note_2_outlined,
                      color: note.pinned
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    title: Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      note.body.isEmpty
                          ? _formatDate(note.createdAt)
                          : '${_formatDate(note.createdAt)}\n${note.body}',
                      maxLines: note.body.isEmpty ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: note.body.isNotEmpty,
                    trailing: PopupMenuButton<_NoteAction>(
                      tooltip: 'Note options',
                      onSelected: (_NoteAction action) {
                        switch (action) {
                          case _NoteAction.pin:
                            _togglePin(note);
                            break;
                          case _NoteAction.delete:
                            _deleteNote(note);
                            break;
                        }
                      },
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<_NoteAction>>[
                        PopupMenuItem<_NoteAction>(
                          value: _NoteAction.pin,
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              note.pinned
                                  ? Icons.push_pin_outlined
                                  : Icons.push_pin,
                            ),
                            title: Text(note.pinned ? 'Unpin' : 'Pin'),
                          ),
                        ),
                        const PopupMenuItem<_NoteAction>(
                          value: _NoteAction.delete,
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.delete_outline),
                            title: Text('Delete'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add note',
        onPressed: _addNote,
        child: const Icon(Icons.add),
      ),
    );
  }
}
