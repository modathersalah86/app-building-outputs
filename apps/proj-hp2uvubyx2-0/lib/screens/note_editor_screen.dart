import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/note_store.dart';
import '../models/note.dart';

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, required this.store, this.note});

  final NoteStore store;
  final Note? note;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late bool _pinned;
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final note = widget.note;
    _titleController = TextEditingController(text: note?.title ?? '');
    _bodyController = TextEditingController(text: note?.body ?? '');
    _pinned = note?.pinned ?? false;
    _titleController.addListener(_onTextChanged);
    _bodyController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _titleController.removeListener(_onTextChanged);
    _bodyController.removeListener(_onTextChanged);
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  bool get _dirty {
    if (_saved) return false;
    final note = widget.note;
    if (note == null) {
      return _titleController.text.trim().isNotEmpty ||
          _bodyController.text.trim().isNotEmpty ||
          _pinned;
    }
    return _titleController.text != note.title ||
        _bodyController.text != note.body ||
        _pinned != note.pinned;
  }

  bool get _canSave =>
      !_saving &&
      (_titleController.text.trim().isNotEmpty ||
          _bodyController.text.trim().isNotEmpty);

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() => _saving = true);
    HapticFeedback.mediumImpact();

    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    final note = widget.note;

    final bool saved;
    if (note == null) {
      saved = await widget.store.addNote(
        title: title,
        body: body,
        pinned: _pinned,
      );
    } else {
      saved = await widget.store.updateNote(
        note.id,
        title: title,
        body: body,
        pinned: _pinned,
      );
    }

    if (!mounted) return;
    if (saved) {
      _saved = true;
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
      _showMessage('Could not save this note. Try again.');
    }
  }

  void _togglePin() {
    setState(() => _pinned = !_pinned);
  }

  Future<void> _delete() async {
    final note = widget.note;
    if (note == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Move note to trash?'),
        content: const Text(
          'You can restore it from the trash for as long as you keep it.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep note'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Move to trash'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final saved = await widget.store.moveToTrash(note.id);
    if (!mounted) return;
    if (saved) {
      _saved = true;
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Moved to trash'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              widget.store.restore(note.id);
            },
          ),
        ),
      );
    } else {
      _showMessage('Could not move this note. Try again.');
    }
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your edits to this note will not be saved.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      _saved = true;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = widget.note;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(note == null ? 'New note' : 'Edit note'),
          actions: <Widget>[
            IconButton(
              onPressed: _togglePin,
              tooltip: _pinned ? 'Unpin note' : 'Pin note',
              isSelected: _pinned,
              icon: const Icon(Icons.push_pin_outlined),
              selectedIcon: const Icon(Icons.push_pin),
            ),
            if (note != null)
              IconButton(
                onPressed: _saving ? null : _delete,
                tooltip: 'Move to trash',
                icon: const Icon(Icons.delete_outline),
              ),
            const SizedBox(width: 4),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextField(
                  controller: _titleController,
                  autofocus: note == null,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Title',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
                const Divider(height: 1),
                const SizedBox(height: 8),
                Expanded(
                  child: TextField(
                    controller: _bodyController,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    expands: true,
                    minLines: null,
                    maxLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      height: 1.5,
                      color: theme.colorScheme.onSurface,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Start writing...',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _canSave ? _save : null,
                    icon: _saving
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: theme.colorScheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.check),
                    label: Text(_saving ? 'Saving...' : 'Save note'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
