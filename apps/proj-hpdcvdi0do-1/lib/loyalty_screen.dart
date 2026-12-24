import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'content.dart';
import 'guide_detail_screen.dart';
import 'scenario_screen.dart';
import 'widgets.dart';

class LoyaltyScreen extends StatelessWidget {
  final VoidCallback onOpenLovePhrases;

  const LoyaltyScreen({super.key, required this.onOpenLovePhrases});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lovePhrase =
        phrases.firstWhere((phrase) => phrase.categoryId == 'love');
    final answered = state.answeredScenarioCount;
    final totalScenarios = scenarios.length;

    final String ctaLabel;
    if (answered == 0) {
      ctaLabel = 'ابدأ مواقف الوفاء';
    } else if (answered < totalScenarios) {
      ctaLabel = 'أكمل مواقف الوفاء';
    } else {
      ctaLabel = 'راجع مواقف الوفاء';
    }

    return CustomScrollView(
      slivers: [
        SliverAppBar.large(
          pinned: true,
          title: const Text('أمانة ووفاء'),
          backgroundColor: scheme.surface,
          surfaceTintColor: Colors.transparent,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const _LoyaltyHero(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ScenarioScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.psychology_alt_rounded),
                  label: Text(ctaLabel),
                ),
              ),
              if (answered > 0) ...[
                const SizedBox(height: 10),
                Text(
                  answered == totalScenarios
                      ? 'نتيجتك: ${state.correctScenarioCount} من $totalScenarios مواقف'
                      : 'أجبت عن $answered من $totalScenarios مواقف',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 24),
              const SectionHeading(
                title: 'ثلاث قواعد تحفظ الود',
                subtitle: 'قبل أن تتكلم، اسأل قلبك: هل هذا أمانة؟',
              ),
              const SizedBox(height: 12),
              _RuleCard(
                icon: Icons.handshake_rounded,
                title: 'لا تتلاعب بمن أخلص لك',
                body:
                    'لا تستغل طيبته ولا تجعل مشاعره وسيلة لمصلحتك. من أخلص لك ينتظر أمانًا لا إدارة.',
                background: scheme.secondaryContainer,
                foreground: scheme.onSecondaryContainer,
                guide: guideById('sincere'),
              ),
              const SizedBox(height: 12),
              _RuleCard(
                icon: Icons.favorite_rounded,
                title: 'لا تخن من أحبك',
                body:
                    'الخيانة لا تبدأ بالفعل فقط، بل بخطوة صغيرة تستصغر فيها الأمانة. ابقَ وفيًا في الحضور والغياب.',
                background: scheme.tertiaryContainer,
                foreground: scheme.onTertiaryContainer,
                guide: guideById('partner'),
              ),
              const SizedBox(height: 12),
              _RuleCard(
                icon: Icons.shield_rounded,
                title: 'احفظ الغائب',
                body:
                    'احفظ السر والعهد والود كما تحفظها أمام الناس. القلب الأمين واحد في السر والعلن.',
                background: scheme.primaryContainer,
                foreground: scheme.onPrimaryContainer,
                guide: guideById('partner'),
              ),
              const SizedBox(height: 24),
              const SectionHeading(
                title: 'كلمات متواضعة عن الحب',
                subtitle: 'الحب الصادق لا يملك ولا يخون.',
              ),
              const SizedBox(height: 12),
              _LovePhrasePreview(phrase: lovePhrase),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    onOpenLovePhrases();
                  },
                  icon: const Icon(Icons.favorite_rounded),
                  label: const Text('كل كلمات الحب'),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _LoyaltyHero extends StatelessWidget {
  const _LoyaltyHero();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: -70,
            left: -40,
            child: IgnorePointer(
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.tertiary.withValues(alpha: 0.12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    TonalIcon(
                      icon: Icons.volunteer_activism_rounded,
                      background: scheme.surface.withValues(alpha: 0.6),
                      foreground: scheme.onTertiaryContainer,
                      size: 48,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'كوكشن يهمس',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onTertiaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'من أخلص لك ليس ملكًا لك، بل أمانة بين يديك.',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: scheme.onTertiaryContainer,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'الوفاء أن تبقى الأمانة نفسها في الحضور والغياب.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onTertiaryContainer,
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

class _RuleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color background;
  final Color foreground;
  final Guide guide;

  const _RuleCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.background,
    required this.foreground,
    required this.guide,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
                    icon: icon,
                    background: background,
                    foreground: foreground,
                    size: 48,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(title, style: theme.textTheme.titleLarge),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                body,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    'تعلّم كيف',
                    style: theme.textTheme.labelLarge
                        ?.copyWith(color: scheme.primary),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded,
                      size: 20, color: scheme.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LovePhrasePreview extends StatelessWidget {
  final HumblePhrase phrase;

  const _LovePhrasePreview({required this.phrase});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CategoryPill(categoryId: 'love'),
              const Spacer(),
              Icon(Icons.format_quote_rounded, color: scheme.tertiary),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            phrase.text,
            style: theme.textTheme.titleLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 8),
          Text(
            phrase.insight,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
