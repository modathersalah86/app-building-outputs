import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/memorial_controller.dart';

Future<void> showAboutMemorialSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        snap: true,
        snapSizes: const <double>[0.8, 0.95],
        builder: (BuildContext context, ScrollController scrollController) {
          return _AboutSheet(scrollController: scrollController);
        },
      );
    },
  );
}

class _AboutSheet extends StatelessWidget {
  const _AboutSheet({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      children: <Widget>[
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.account_balance_rounded,
              size: 36,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'عن نصب تذكاري',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'مساحة رقمية لتخليد صور جيش السودان وشهدائه، تجمع الحكايات في معرض هادئ وتتيح لك حفظ ما يلامس قلبك.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        const _AboutFeature(
          icon: Icons.photo_library_outlined,
          title: 'معرض الذاكرة',
          body:
              'لوحات تذكارية وحكايات قصيرة يمكنك تصفحها حسب القسم أو البحث فيها.',
        ),
        const SizedBox(height: 12),
        const _AboutFeature(
          icon: Icons.favorite_border_rounded,
          title: 'مفضلتك الخاصة',
          body:
              'احفظ الحكايات التي تريد العودة إليها، وستبقى في مفضلتك خلال هذه الجلسة.',
        ),
        const SizedBox(height: 12),
        const _AboutFeature(
          icon: Icons.auto_awesome_rounded,
          title: 'محتوى رمزي',
          body:
              'الأسماء واللوحات هنا رموز تكريمية لروح الجندي السوداني، وليست سجلات رسمية لأشخاص أو وقائع.',
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.tertiaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.info_outline_rounded,
                color: scheme.onTertiaryContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'هذا التطبيق مساحة للذكرى والوفاء، لا للتصنيف أو الإقصاء. كل التحية لكل من يحمي الوطن.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onTertiaryContainer,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.check_rounded),
          label: const Text('فهمت'),
        ),
      ],
    );
  }
}

class _AboutFeature extends StatelessWidget {
  const _AboutFeature({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: scheme.onPrimaryContainer, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showClearFavoritesSheet(
  BuildContext context,
  MemorialController controller,
) async {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final bool? confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.58,
        minChildSize: 0.42,
        maxChildSize: 0.85,
        snap: true,
        snapSizes: const <double>[0.58, 0.85],
        builder: (BuildContext context, ScrollController scrollController) {
          return _ClearFavoritesSheet(scrollController: scrollController);
        },
      );
    },
  );
  if (confirmed ?? false) {
    controller.clearFavorites();
    HapticFeedback.mediumImpact();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(
        duration: Duration(seconds: 2),
        content: Text('تمت إزالة كل الحكايات من المفضلة'),
      ),
    );
  }
}

class _ClearFavoritesSheet extends StatelessWidget {
  const _ClearFavoritesSheet({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
      children: <Widget>[
        Center(
          child: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.delete_sweep_outlined,
              size: 34,
              color: scheme.onErrorContainer,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'إزالة كل المفضلة؟',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'ستُحذف الحكايات المحفوظة من قائمتك، ويمكنك إضافتها مجددًا في أي وقت.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('إلغاء'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                ),
                child: const Text('إزالة الكل'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
