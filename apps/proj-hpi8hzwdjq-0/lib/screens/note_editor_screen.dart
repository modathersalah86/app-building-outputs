import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../state/notes_store.dart';
import '../theme/tag_palette.dart';

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, this.note});

  final Note? note;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late NoteTag _tag;
  late bool _isFavorite;
  String? _error;

  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    final note = widget.note;
    _titleController = TextEditingController(text: note?.title ?? '');
    _bodyController = TextEditingController(text: note?.body ?? '');
    _tag = note?.tag ?? NoteTag.personal;
    _isFavorite = note?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _handleChanged(String _) {
    if (_error != null &&
        (_titleController.text.trim().isNotEmpty ||
            _bodyController.text.trim().isNotEmpty)) {
      setState(() => _error = null);
    }
  }

  void _save() {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();
    if (title.isEmpty && body.isEmpty) {
      HapticFeedback.heavyImpact();
      setState(() => _error = 'أضف عنواناً أو نصاً للملاحظة قبل الحفظ.');
      return;
    }

    final store = NotesScope.of(context);
    final existing = widget.note;
    if (existing == null) {
      store.addNote(
        title: title,
        body: body,
        tag: _tag,
        isFavorite: _isFavorite,
      );
    } else {
      store.updateNote(
        existing.copyWith(
          title: title,
          body: body,
          tag: _tag,
          isFavorite: _isFavorite,
        ),
      );
    }

    HapticFeedback.lightImpact();
    Navigator.of(context).pop(true);
  }

  Future<void> _confirmDelete() async {
    final note = widget.note;
    if (note == null) return;

    final scheme = Theme.of(context).colorScheme;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
        title: const Text('حذف الملاحظة؟'),
        content: const Text(
          'هل تريد حذف هذه الملاحظة؟ يمكنك التراجع فوراً بعد الحذف.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) return;

    final store = NotesScope.of(context);
    final removed = store.removeNote(note.id);
    if (removed == null) return;

    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل الملاحظة' : 'ملاحظة جديدة'),
        actions: [
          if (_isEditing)
            IconButton(
              onPressed: _confirmDelete,
              tooltip: 'حذف الملاحظة',
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الوسم',
                      style: textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in NoteTag.values)
                          _TagChoice(
                            tag: tag,
                            selected: _tag == tag,
                            onSelected: () {
                              HapticFeedback.selectionClick();
                              setState(() => _tag = tag);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: _titleController,
                      onChanged: _handleChanged,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 1,
                      maxLines: 2,
                      style: textTheme.titleLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'العنوان',
                        hintText: 'عنوان الملاحظة',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _bodyController,
                      onChanged: _handleChanged,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 8,
                      maxLines: null,
                      style: textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurface,
                        height: 1.7,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'النص',
                        hintText: 'اكتب أفكارك هنا...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                size: 20,
                                color: scheme.onErrorContainer,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: scheme.onErrorContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilterChip(
                      selected: _isFavorite,
                      onSelected: (value) {
                        HapticFeedback.selectionClick();
                        setState(() => _isFavorite = value);
                      },
                      showCheckmark: false,
                      avatar: Icon(
                        _isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 18,
                        color: _isFavorite
                            ? scheme.onTertiaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                      label: Text(
                        _isFavorite ? 'في المفضلة' : 'إضافة إلى المفضلة',
                      ),
                      selectedColor: scheme.tertiaryContainer,
                      backgroundColor: scheme.surfaceContainerHigh,
                      side: BorderSide(
                        color: _isFavorite
                            ? scheme.onTertiaryContainer.withValues(alpha: 0.35)
                            : scheme.outlineVariant.withValues(alpha: 0.5),
                      ),
                      labelStyle: textTheme.labelLarge?.copyWith(
                        color: _isFavorite
                            ? scheme.onTertiaryContainer
                            : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(
                  top: BorderSide(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(
                      _isEditing ? 'حفظ التعديلات' : 'حفظ الملاحظة',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChoice extends StatelessWidget {
  const _TagChoice({
    required this.tag,
    required this.selected,
    required this.onSelected,
  });

  final NoteTag tag;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = tagColorsFor(tag, theme.brightness);

    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      avatar: Icon(
        tag.icon,
        size: 18,
        color: selected ? colors.foreground : scheme.onSurfaceVariant,
      ),
      label: Text(tag.label),
      selectedColor: colors.background,
      backgroundColor: scheme.surfaceContainerHigh,
      side: BorderSide(
        color: selected
            ? colors.accent.withValues(alpha: 0.65)
            : scheme.outlineVariant.withValues(alpha: 0.5),
      ),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? colors.foreground : scheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    );
  }
}
