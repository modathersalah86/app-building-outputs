import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'content.dart';
import 'guide_detail_screen.dart';
import 'theme.dart';
import 'widgets.dart';

class RespectScreen extends StatelessWidget {
  const RespectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          pinned: true,
          title: const Text('فن التعامل'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const _RespectIntro(),
              const SizedBox(height: 24),
              const SectionHeading(
                title: 'أدلة قصيرة تهدي قلبك',
                subtitle: 'اضغط على أي دليل لتقرأه وتطبّق خطواته.',
              ),
              const SizedBox(height: 12),
              for (final guide in guides)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _GuideCard(guide: guide),
                ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _RespectIntro extends StatelessWidget {
  const _RespectIntro();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandMark(size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'التواضع في التعامل',
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'ليس ضعفًا، بل قوة تعرف كيف تحترم الناس جميعًا: كبيرهم وصغيرهم، ومن أخلص لك ومن تحب.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PrincipleChip(
                icon: Icons.elderly_rounded,
                label: 'وقار الكبير',
                background: scheme.primaryContainer,
                foreground: scheme.onPrimaryContainer,
              ),
              _PrincipleChip(
                icon: Icons.child_care_rounded,
                label: 'رحمة الصغير',
                background: scheme.secondaryContainer,
                foreground: scheme.onSecondaryContainer,
              ),
              _PrincipleChip(
                icon: Icons.handshake_rounded,
                label: 'أمانة المخلص',
                background: scheme.surfaceContainerHighest,
                foreground: scheme.onSurface,
              ),
              _PrincipleChip(
                icon: Icons.favorite_rounded,
                label: 'وفاء الحبيب',
                background: scheme.tertiaryContainer,
                foreground: scheme.onTertiaryContainer,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrincipleChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;

  const _PrincipleChip({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: foreground),
          ),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  final Guide guide;

  const _GuideCard({required this.guide});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final palette = _guidePalette(context, guide.id);
    final read = state.isGuideRead(guide.id);
    final applied = state.actionCountFor(guide.id);
    final total = guide.practices.length;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => GuideDetailScreen(guide: guide),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TonalIcon(
                    icon: guide.icon,
                    background: palette.background,
                    foreground: palette.foreground,
                    size: 52,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(guide.title, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 2),
                        Text(
                          guide.subtitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: palette.foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                guide.summary,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : applied / total,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(999),
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: palette.foreground,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$applied من $total خطوات',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (read) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.check_circle_rounded,
                        size: 18, color: semantic.success),
                    const SizedBox(width: 6),
                    Text(
                      'تمت القراءة',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: semantic.success,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

({Color background, Color foreground}) _guidePalette(
    BuildContext context, String guideId) {
  final scheme = Theme.of(context).colorScheme;
  return switch (guideId) {
    'elderly' => (
        background: scheme.primaryContainer,
        foreground: scheme.onPrimaryContainer
      ),
    'young' => (
        background: scheme.secondaryContainer,
        foreground: scheme.onSecondaryContainer
      ),
    'sincere' => (
        background: scheme.surfaceContainerHighest,
        foreground: scheme.onSurface
      ),
    'partner' => (
        background: scheme.tertiaryContainer,
        foreground: scheme.onTertiaryContainer
      ),
    _ => (
        background: scheme.primaryContainer,
        foreground: scheme.onPrimaryContainer
      ),
  };
}
