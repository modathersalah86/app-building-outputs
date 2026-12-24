import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'content.dart';
import 'theme.dart';
import 'widgets.dart';

class GuideDetailScreen extends StatelessWidget {
  final Guide guide;

  const GuideDetailScreen({super.key, required this.guide});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final read = state.isGuideRead(guide.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            pinned: true,
            title: Text(guide.title),
            backgroundColor: scheme.surface,
            surfaceTintColor: Colors.transparent,
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _GuideHeader(guide: guide),
                const SizedBox(height: 24),
                SectionHeading(
                  title: 'افعل',
                  subtitle: 'خطوات صغيرة تطبّقها اليوم. اضغط على ما التزمت به.',
                  trailing: _CountBadge(
                    text:
                        '${state.actionCountFor(guide.id)} من ${guide.practices.length}',
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < guide.practices.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _PracticeTile(
                      guideId: guide.id,
                      index: i,
                      text: guide.practices[i],
                    ),
                  ),
                const SizedBox(height: 18),
                const SectionHeading(
                  title: 'تجنّب',
                  subtitle: 'أخطاء بسيطة تُفسد الود.',
                ),
                const SizedBox(height: 12),
                for (final caution in guide.cautions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _CautionTile(text: caution),
                  ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.format_quote_rounded,
                        color: scheme.onTertiaryContainer,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '«${guide.closing}»',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onTertiaryContainer,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (!read)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        state.toggleGuideRead(guide.id);
                      },
                      icon: const Icon(Icons.check_circle_outline_rounded),
                      label: const Text('أتممت القراءة'),
                    ),
                  )
                else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: semantic.successContainer,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          color: semantic.onSuccessContainer,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'أحسنت، أتممت هذا الدليل.',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: semantic.onSuccessContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        state.toggleGuideRead(guide.id);
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('إلغاء وضع المقروء'),
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideHeader extends StatelessWidget {
  final Guide guide;

  const _GuideHeader({required this.guide});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TonalIcon(
                icon: guide.icon,
                background: scheme.surface.withValues(alpha: 0.55),
                foreground: scheme.onPrimaryContainer,
                size: 56,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guide.subtitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      guide.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            guide.summary,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  final String text;

  const _CountBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: scheme.onSecondaryContainer,
            ),
      ),
    );
  }
}

class _PracticeTile extends StatelessWidget {
  final String guideId;
  final int index;
  final String text;

  const _PracticeTile({
    required this.guideId,
    required this.index,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final done = state.isActionDone(guideId, index);

    return Material(
      color: done ? semantic.successContainer : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: done
              ? semantic.success.withValues(alpha: 0.45)
              : scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: CheckboxListTile(
        value: done,
        onChanged: (_) {
          HapticFeedback.selectionClick();
          state.toggleAction(guideId, index);
        },
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: semantic.success,
        checkColor: semantic.onSuccess,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsetsDirectional.only(start: 8, end: 12),
        title: Text(
          text,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: done ? semantic.onSuccessContainer : scheme.onSurface,
            fontWeight: done ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _CautionTile extends StatelessWidget {
  final String text;

  const _CautionTile({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.block_rounded,
              size: 18,
              color: scheme.onErrorContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: theme.textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
