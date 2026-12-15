import 'package:flutter/material.dart';

import '../data/note_store.dart';
import '../models/note.dart';
import '../widgets/note_card.dart';
import '../widgets/skeleton_list.dart';
import '../widgets/status_view.dart';
import 'note_editor_screen.dart';

extension _SectionText on NoteSection {
  String get label => switch (this) {
        NoteSection.notes => 'All notes',
        NoteSection.pinned => 'Pinned',
        NoteSection.trash => 'Trash',
      };
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final NoteStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  NoteSection _section = NoteSection.notes;
  bool _searching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.store.loadIfNeeded();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  bool get _isTrash => _section == NoteSection.trash;

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) {
        _searchController.clear();
        _searchFocus.unfocus();
      }
    });
    if (_searching) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocus.requestFocus();
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
    if (_searching) _searchFocus.requestFocus();
  }

  void _selectSection(int index) {
    final section = NoteSection.values[index];
    if (section == _section) return;
    setState(() {
      _section = section;
      if (section == NoteSection.trash && _searching) {
        _searchController.clear();
      }
    });
  }

  Future<void> _openEditor([Note? note]) async {
    FocusScope.of(context).unfocus();
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => NoteEditorScreen(
          store: widget.store,
          note: note,
        ),
      ),
    );
  }

  Future<void> _openNewNote() async {
    if (_section == NoteSection.pinned) {
      setState(() => _section = NoteSection.notes);
    }
    if (_searchController.text.isNotEmpty) {
      _clearSearch();
    }
    await _openEditor();
  }

  void _showSnack(String message, {VoidCallback? onUndo}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: onUndo == null
              ? null
              : SnackBarAction(label: 'Undo', onPressed: onUndo),
        ),
      );
  }

  Future<void> _handleAction(Note note, NoteCardAction action) async {
    final store = widget.store;
    switch (action) {
      case NoteCardAction.edit:
        await _openEditor(note);
      case NoteCardAction.pin:
        final saved = await store.setPinned(note.id, true);
        if (!saved && mounted) _showSnack('Could not pin this note.');
      case NoteCardAction.unpin:
        final saved = await store.setPinned(note.id, false);
        if (!saved && mounted) _showSnack('Could not unpin this note.');
      case NoteCardAction.trash:
        final saved = await store.moveToTrash(note.id);
        if (!mounted) return;
        if (saved) {
          _showSnack(
            'Moved to trash',
            onUndo: () {
              store.restore(note.id);
            },
          );
        } else {
          _showSnack('Could not move this note.');
        }
      case NoteCardAction.restore:
        final saved = await store.restore(note.id);
        if (!mounted) return;
        _showSnack(
          saved ? 'Note restored' : 'Could not restore this note.',
        );
      case NoteCardAction.deleteForever:
        final confirmed = await _confirmDeleteForever();
        if (confirmed != true) return;
        final saved = await store.deleteForever(note.id);
        if (!mounted) return;
        _showSnack(saved ? 'Note deleted' : 'Could not delete this note.');
    }
  }

  Future<bool?> _confirmDeleteForever() {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        final colors = Theme.of(context).colorScheme;
        return AlertDialog(
          title: const Text('Delete note forever?'),
          content: const Text(
            'This note will be removed from this device for good.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete forever'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _emptyTrash() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        final colors = Theme.of(context).colorScheme;
        return AlertDialog(
          title: const Text('Empty trash?'),
          content: const Text(
            'All notes in the trash will be removed from this device for good.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep notes'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Empty trash'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    final saved = await widget.store.emptyTrash();
    if (!mounted) return;
    _showSnack(saved ? 'Trash emptied' : 'Could not empty trash. Try again.');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (BuildContext context, Widget? child) {
        final store = widget.store;
        final query = _searchController.text;
        final notes = store.visibleNotes(_section, query: query);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Simple Notes'),
            actions: <Widget>[
              IconButton(
                onPressed: _toggleSearch,
                tooltip: _searching ? 'Close search' : 'Search notes',
                icon: Icon(_searching ? Icons.close : Icons.search),
              ),
              if (_isTrash)
                IconButton(
                  onPressed: !store.hasTrashedNotes || store.isLoading
                      ? null
                      : _emptyTrash,
                  tooltip: 'Empty trash',
                  icon: const Icon(Icons.delete_sweep_outlined),
                )
              else
                IconButton(
                  onPressed: _openNewNote,
                  tooltip: 'New note',
                  icon: const Icon(Icons.note_add_outlined),
                ),
              const SizedBox(width: 4),
            ],
            bottom: _searching
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(68),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: SearchBar(
                        controller: _searchController,
                        focusNode: _searchFocus,
                        hintText: 'Search ${_section.label.toLowerCase()}',
                        leading: const Icon(Icons.search),
                        trailing: <Widget>[
                          if (query.isNotEmpty)
                            IconButton(
                              onPressed: _clearSearch,
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close),
                            ),
                        ],
                        onChanged: (_) => setState(() {}),
                        elevation: const WidgetStatePropertyAll<double>(0),
                        backgroundColor: WidgetStatePropertyAll<Color>(
                          Theme.of(context).colorScheme.surfaceContainerHigh,
                        ),
                        textInputAction: TextInputAction.search,
                      ),
                    ),
                  )
                : null,
          ),
          body: _buildBody(notes, query),
          floatingActionButton: _isTrash
              ? null
              : FloatingActionButton.extended(
                  onPressed: _openNewNote,
                  icon: const Icon(Icons.add),
                  label: const Text('New note'),
                ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _section.index,
            onDestinationSelected: _selectSection,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.notes_outlined),
                selectedIcon: Icon(Icons.notes),
                label: 'All notes',
              ),
              NavigationDestination(
                icon: Icon(Icons.push_pin_outlined),
                selectedIcon: Icon(Icons.push_pin),
                label: 'Pinned',
              ),
              NavigationDestination(
                icon: Icon(Icons.delete_outline),
                selectedIcon: Icon(Icons.delete),
                label: 'Trash',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(List<Note> notes, String query) {
    final store = widget.store;

    if (store.isLoading) {
      return const SkeletonList();
    }

    if (store.loadError != null) {
      return StatusView(
        isError: true,
        icon: Icons.folder_off_outlined,
        title: 'Cannot load notes',
        message: store.loadError!,
        actionLabel: 'Try again',
        actionIcon: Icons.refresh,
        onAction: store.load,
      );
    }

    if (notes.isEmpty) {
      if (query.trim().isNotEmpty) {
        return StatusView(
          icon: Icons.search_off,
          title: 'No matches',
          message:
              'Try a different word, or clear the search to see every note.',
          actionLabel: 'Clear search',
          actionIcon: Icons.close,
          onAction: _clearSearch,
        );
      }
      return switch (_section) {
        NoteSection.notes => StatusView(
            icon: Icons.note_alt_outlined,
            title: 'No notes yet',
            message:
                'Capture a thought, a list, or a quick reminder. Your notes stay on this device.',
            actionLabel: 'Create note',
            actionIcon: Icons.add,
            onAction: _openNewNote,
          ),
        NoteSection.pinned => StatusView(
            icon: Icons.push_pin_outlined,
            title: 'Nothing pinned',
            message: 'Pin the notes you want to keep within easy reach.',
            actionLabel: 'Browse all notes',
            actionIcon: Icons.notes_outlined,
            onAction: () => _selectSection(NoteSection.notes.index),
          ),
        NoteSection.trash => const StatusView(
            icon: Icons.delete_outline,
            title: 'Trash is empty',
            message:
                'Notes you delete will wait here until you remove them for good.',
          ),
      };
    }

    final countLabel = notes.length == 1 ? '1 note' : '${notes.length} notes';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
          child: Row(
            children: <Widget>[
              Text(
                _section.label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const Spacer(),
              Text(
                countLabel,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            itemCount: notes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (BuildContext context, int index) {
              final note = notes[index];
              return NoteCard(
                key: ValueKey<String>(note.id),
                note: note,
                trashed: _isTrash,
                onTap: _isTrash ? null : () => _openEditor(note),
                onAction: (NoteCardAction action) =>
                    _handleAction(note, action),
              );
            },
          ),
        ),
      ],
    );
  }
}
