import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/memorial_item.dart';
import '../state/memorial_controller.dart';
import '../utils/format.dart';
import '../widgets/memorial_card.dart';
import 'detail_screen.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key, required this.controller});

  final MemorialController controller;

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  MemorialKind? _kind;
  bool _isGrid = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectKind(MemorialKind? kind) {
    HapticFeedback.selectionClick();
    setState(() => _kind = kind);
  }

  void _toggleLayout() {
    HapticFeedback.selectionClick();
    setState(() => _isGrid = !_isGrid);
  }

  void _clearQuery() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _resetFilters() {
    HapticFeedback.selectionClick();
    _searchController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _query = '';
      _kind = null;
    });
  }

  void _openItem(MemorialItem item) {
    final String tag = 'gallery-${item.id}';
    FocusScope.of(context).unfocus();
    openMemorialDetail(
      context,
      controller: widget.controller,
      item: item,
      heroTag: tag,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? child) {
        final ThemeData theme = Theme.of(context);
        final ColorScheme scheme = theme.colorScheme;
        final List<MemorialItem> items = widget.controller.filtered(
          kind: _kind,
          query: _query,
        );
        final bool filtering = _kind != null || _query.trim().isNotEmpty;
        final double textScale = MediaQuery.textScalerOf(context).scale(1);
        final double gridExtent =
            252 + (textScale - 1).clamp(0.0, 1.5).toDouble() * 132;

        return CustomScrollView(
          key: const PageStorageKey<String>('gallery-scroll'),
          slivers: <Widget>[
            SliverAppBar.large(
              pinned: true,
              title: const Text('المعرض'),
              actions: <Widget>[
                IconButton(
                  tooltip: _isGrid ? 'عرض القائمة' : 'عرض الشبكة',
                  onPressed: _toggleLayout,
                  icon: Icon(
                    _isGrid
                        ? Icons.view_agenda_outlined
                        : Icons.grid_view_rounded,
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TextField(
                      controller: _searchController,
                      onChanged: (String value) =>
                          setState(() => _query = value),
                      textInputAction: TextInputAction.search,
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      decoration: InputDecoration(
                        hintText: 'ابحث بالاسم أو المنطقة',
                        hintMaxLines: 1,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'مسح البحث',
                                onPressed: _clearQuery,
                                icon: const Icon(Icons.close_rounded),
                              ),
                        filled: true,
                        fillColor: scheme.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: scheme.outlineVariant.withValues(
                              alpha: 0.65,
                            ),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: scheme.primary,
                            width: 1.8,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          ChoiceChip(
                            label: const Text('الكل'),
                            selected: _kind == null,
                            onSelected: (_) => _selectKind(null),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('شهداء'),
                            selected: _kind == MemorialKind.martyr,
                            onSelected: (_) => _selectKind(MemorialKind.martyr),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('جيش'),
                            selected: _kind == MemorialKind.army,
                            onSelected: (_) => _selectKind(MemorialKind.army),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '${arabicDigits(items.length)} من الحكايات',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (filtering)
                          TextButton.icon(
                            onPressed: _resetFilters,
                            icon: const Icon(
                              Icons.restart_alt_rounded,
                              size: 18,
                            ),
                            label: const Text('إعادة الضبط'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _NoResults(onReset: _resetFilters),
              )
            else if (_isGrid)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisExtent: gridExtent,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  delegate: SliverChildBuilderDelegate((
                    BuildContext context,
                    int index,
                  ) {
                    final MemorialItem item = items[index];
                    return MemorialCard(
                      item: item,
                      controller: widget.controller,
                      heroTag: 'gallery-${item.id}',
                      onTap: () => _openItem(item),
                    );
                  }, childCount: items.length),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((
                    BuildContext context,
                    int index,
                  ) {
                    final MemorialItem item = items[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == items.length - 1 ? 0 : 12,
                      ),
                      child: MemorialListTile(
                        item: item,
                        controller: widget.controller,
                        heroTag: 'gallery-${item.id}',
                        onTap: () => _openItem(item),
                      ),
                    );
                  }, childCount: items.length),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 40,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'لا توجد نتائج مطابقة',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'جرّب كلمة أخرى أو اختر قسمًا مختلفًا.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('عرض كل الحكايات'),
            ),
          ],
        ),
      ),
    );
  }
}
