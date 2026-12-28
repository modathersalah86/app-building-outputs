import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../state/notes_store.dart';
import '../theme/tag_palette.dart';
import '../utils/formatters.dart';

class TagsPage extends StatelessWidget {
  const TagsPage({super.key, required this.onShowTag});

  final ValueChanged<NoteTag> onShowTag;

  @override
  Widget build(BuildContext context) {
    final store = NotesScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final allNotes = store.notes;

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('الوسوم'),
          pinned: true,
          backgroundColor: scheme.surface,
          foregroundColor: scheme.onSurface,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: SliverToBoxAdapter(
            child: Text(
              'نظّم ملاحظاتك حسب الوسم، واضغط على أي وسم لعرض ملاحظاته.',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.6,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final tag = NoteTag.values[index];
                final tagNotes = allNotes
                    .where((note) => note.tag == tag)
                    .toList(growable: false);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TagOverviewCard(
                    tag: tag,
                    notes: tagNotes,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onShowTag(tag);
                    },
                  ),
                );
              },
              childCount: NoteTag.values.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _TagOverviewCard extends StatelessWidget {
  const _TagOverviewCard({
    required this.tag,
    required this.notes,
    required this.onTap,
  });

  final NoteTag tag;
  final List<Note> notes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final colors = tagColorsFor(tag, theme.brightness);
    final latest = notes.isEmpty ? null : notes.first;
    final subtitle = latest == null
        ? 'لا توجد ملاحظات بهذا الوسم بعد'
        : '${formatNoteCount(notes.length)} · آخر ملاحظة: ${latest.displayTitle}';

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(tag.icon, color: colors.foreground, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tag.label,
                            style: textTheme.titleMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_left_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
