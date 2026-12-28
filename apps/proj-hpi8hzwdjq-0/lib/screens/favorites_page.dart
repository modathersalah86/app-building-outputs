import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/notes_store.dart';
import '../utils/note_actions.dart';
import '../widgets/empty_state.dart';
import '../widgets/note_card.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key, required this.onBrowseNotes});

  final VoidCallback onBrowseNotes;

  @override
  Widget build(BuildContext context) {
    final store = NotesScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final favorites = store.favoriteNotes;

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          title: const Text('المفضلة'),
          pinned: true,
          backgroundColor: scheme.surface,
          foregroundColor: scheme.onSurface,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
        ),
        if (favorites.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'لا توجد ملاحظات مفضلة',
              message:
                  'اضغط على القلب في أي ملاحظة لتظهر هنا وتسهل عليك الرجوع إليها.',
              actionLabel: 'تصفح الملاحظات',
              actionIcon: Icons.sticky_note_2_outlined,
              onAction: onBrowseNotes,
            ),
          )
        else ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverToBoxAdapter(
              child: Text(
                'ملاحظاتك المهمة في مكان واحد.',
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
                  final note = favorites[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: NoteCard(
                      note: note,
                      onTap: () => openNoteEditor(context, note: note),
                      onToggleFavorite: () {
                        HapticFeedback.selectionClick();
                        store.toggleFavorite(note.id);
                      },
                      onEdit: () => openNoteEditor(context, note: note),
                      onDelete: () => deleteNoteWithUndo(context, note),
                    ),
                  );
                },
                childCount: favorites.length,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
