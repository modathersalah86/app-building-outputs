import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../state/notes_store.dart';
import '../theme/tag_palette.dart';
import '../utils/formatters.dart';
import '../utils/note_actions.dart';
import '../widgets/empty_state.dart';
import '../widgets/note_card.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({super.key, required this.searchController});

  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    final store = NotesScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    if (!store.hasNotes) {
      return CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          _buildAppBar(scheme),
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.edit_note_rounded,
              title: 'لا توجد ملاحظات بعد',
              message: 'ابدأ بتدوين فكرتك الأولى، وستظهر ملاحظاتك هنا.',
              actionLabel: 'إنشاء ملاحظة',
              actionIcon: Icons.add_rounded,
              onAction: () {
                searchController.clear();
                store.clearFilters();
                openNoteEditor(context);
              },
            ),
          ),
        ],
      );
    }

    final notes = store.filteredNotes;
    final isFiltering = store.hasActiveFilters;

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        _buildAppBar(scheme),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: () => openNoteEditor(context),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('ملاحظة جديدة'),
                ),
                const SizedBox(height: 16),
                SearchBar(
                  controller: searchController,
                  hintText: 'ابحث في العنوان أو النص',
                  leading: Icon(
                    Icons.search_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                  trailing: [
                    if (store.query.isNotEmpty)
                      IconButton(
                        onPressed: () {
                          searchController.clear();
                          store.setQuery('');
                        },
                        tooltip: 'مسح البحث',
                        icon: const Icon(Icons.close_rounded),
                      ),
                  ],
                  onChanged: store.setQuery,
                  onSubmitted: (_) => FocusScope.of(context).unfocus(),
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  textInputAction: TextInputAction.search,
                  textStyle: WidgetStatePropertyAll(
                    textTheme.bodyLarge?.copyWith(color: scheme.onSurface),
                  ),
                  hintStyle: WidgetStatePropertyAll(
                    textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  elevation: const WidgetStatePropertyAll(0),
                  backgroundColor: WidgetStatePropertyAll(
                    scheme.surfaceContainerHigh,
                  ),
                  side: WidgetStatePropertyAll(
                    BorderSide(
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
                const SizedBox(height: 16),
                _TagFilterBar(store: store),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isFiltering ? 'نتائج البحث' : 'ملاحظاتك',
                        style: textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        formatNoteCount(notes.length),
                        style: textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        if (notes.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.search_off_rounded,
              title: 'لا توجد نتائج مطابقة',
              message: 'جرّب كلمة أخرى أو أعد تعيين الوسم للعثور على ملاحظاتك.',
              actionLabel: 'مسح البحث والوسوم',
              actionIcon: Icons.filter_alt_off_rounded,
              primaryAction: false,
              onAction: () {
                searchController.clear();
                store.clearFilters();
              },
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final note = notes[index];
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
                childCount: notes.length,
              ),
            ),
          ),
      ],
    );
  }

  SliverAppBar _buildAppBar(ColorScheme scheme) {
    return SliverAppBar.large(
      title: const Text('ملاحظات'),
      pinned: true,
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
    );
  }
}

class _TagFilterBar extends StatelessWidget {
  const _TagFilterBar({required this.store});

  final NotesStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          _TagFilterChip(
            label: 'الكل',
            icon: Icons.apps_rounded,
            selected: store.tagFilter == null,
            background: scheme.primaryContainer,
            foreground: scheme.onPrimaryContainer,
            onTap: () => store.setTagFilter(null),
          ),
          for (final tag in NoteTag.values) ...[
            const SizedBox(width: 8),
            Builder(
              builder: (context) {
                final colors = tagColorsFor(
                  tag,
                  Theme.of(context).brightness,
                );
                return _TagFilterChip(
                  label: tag.label,
                  icon: tag.icon,
                  selected: store.tagFilter == tag,
                  background: colors.background,
                  foreground: colors.foreground,
                  onTap: () => store.setTagFilter(tag),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _TagFilterChip extends StatelessWidget {
  const _TagFilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final effectiveForeground = selected ? foreground : scheme.onSurfaceVariant;

    return FilterChip(
      selected: selected,
      onSelected: (_) {
        HapticFeedback.selectionClick();
        onTap();
      },
      showCheckmark: false,
      avatar: Icon(icon, size: 18, color: effectiveForeground),
      label: Text(label),
      selectedColor: background,
      backgroundColor: scheme.surfaceContainerHigh,
      side: BorderSide(
        color: selected
            ? foreground.withValues(alpha: 0.5)
            : scheme.outlineVariant.withValues(alpha: 0.5),
      ),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: effectiveForeground,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    );
  }
}
