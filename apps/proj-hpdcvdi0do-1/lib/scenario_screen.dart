import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_state.dart';
import 'content.dart';
import 'theme.dart';
import 'widgets.dart';

class ScenarioScreen extends StatefulWidget {
  const ScenarioScreen({super.key});

  @override
  State<ScenarioScreen> createState() => _ScenarioScreenState();
}

class _ScenarioScreenState extends State<ScenarioScreen> {
  final ScrollController _scrollController = ScrollController();
  int _index = 0;
  bool _showResult = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    _initialized = true;
    final state = AppScope.of(context);
    final firstUnanswered = scenarios.indexWhere(
      (scenario) => state.scenarioAnswer(scenario.id) == null,
    );
    if (firstUnanswered == -1) {
      _showResult = true;
      _index = scenarios.length - 1;
    } else {
      _index = firstUnanswered;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _goNext() {
    HapticFeedback.lightImpact();
    setState(() {
      if (_index >= scenarios.length - 1) {
        _showResult = true;
      } else {
        _index++;
      }
    });
    _scrollToTop();
  }

  void _retry() {
    HapticFeedback.lightImpact();
    AppScope.of(context).resetScenarios();
    setState(() {
      _showResult = false;
      _index = 0;
    });
    _scrollToTop();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = scenarios.length;

    if (_showResult) {
      final results = [
        for (final scenario in scenarios)
          state.scenarioAnswer(scenario.id) ==
              scenario.options.indexWhere((option) => option.isBest),
      ];
      return Scaffold(
        body: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverAppBar.large(
              pinned: true,
              title: const Text('مواقف الوفاء'),
              backgroundColor: scheme.surface,
              surfaceTintColor: Colors.transparent,
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _ResultView(
                    results: results,
                    score: state.correctScenarioCount,
                    total: total,
                    onRetry: _retry,
                    onBack: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop();
                    },
                  ),
                ]),
              ),
            ),
          ],
        ),
      );
    }

    final scenario = scenarios[_index];
    final answer = state.scenarioAnswer(scenario.id);
    final isLast = _index == total - 1;
    final progress = (answer == null ? _index : _index + 1) / total;

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar.large(
            pinned: true,
            title: const Text('مواقف الوفاء'),
            backgroundColor: scheme.surface,
            surfaceTintColor: Colors.transparent,
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.55),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'الموقف ${_index + 1} من $total',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          Icon(
                            Icons.psychology_alt_rounded,
                            color: scheme.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(999),
                        backgroundColor: scheme.surfaceContainerHighest,
                        color: scheme.primary,
                        semanticsLabel: 'تقدم المواقف',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          TonalIcon(
                            icon: Icons.forum_rounded,
                            background: scheme.surface.withValues(alpha: 0.55),
                            foreground: scheme.onPrimaryContainer,
                            size: 44,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'موقف يحتاج قلبًا أمينًا',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        scenario.question,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onPrimaryContainer,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < scenario.options.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _OptionTile(
                      option: scenario.options[i],
                      selected: answer == i,
                      revealed: answer != null,
                      onTap: answer == null
                          ? () {
                              if (scenario.options[i].isBest) {
                                HapticFeedback.lightImpact();
                              } else {
                                HapticFeedback.selectionClick();
                              }
                              state.answerScenario(scenario.id, i);
                            }
                          : null,
                    ),
                  ),
                if (answer != null) ...[
                  const SizedBox(height: 6),
                  _FeedbackCard(option: scenario.options[answer]),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _goNext,
                      icon: Icon(
                        isLast
                            ? Icons.emoji_events_rounded
                            : Icons.arrow_forward_rounded,
                      ),
                      label: Text(isLast ? 'اعرض النتيجة' : 'الموقف التالي'),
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

class _OptionTile extends StatelessWidget {
  final ScenarioOption option;
  final bool selected;
  final bool revealed;
  final VoidCallback? onTap;

  const _OptionTile({
    required this.option,
    required this.selected,
    required this.revealed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);

    final Color background;
    final Color border;
    final Color foreground;
    final IconData icon;
    final bool highlightBest = revealed && option.isBest;
    final bool wrongSelection = revealed && selected && !option.isBest;

    if (wrongSelection) {
      background = scheme.errorContainer;
      border = scheme.error.withValues(alpha: 0.5);
      foreground = scheme.onErrorContainer;
      icon = Icons.cancel_rounded;
    } else if (highlightBest) {
      background = semantic.successContainer;
      border = semantic.success.withValues(alpha: 0.55);
      foreground = semantic.onSuccessContainer;
      icon = Icons.check_circle_rounded;
    } else if (revealed) {
      background = scheme.surfaceContainerLow;
      border = scheme.outlineVariant.withValues(alpha: 0.45);
      foreground = scheme.onSurfaceVariant;
      icon = Icons.radio_button_unchecked_rounded;
    } else {
      background = scheme.surfaceContainerLow;
      border = scheme.outlineVariant.withValues(alpha: 0.6);
      foreground = scheme.onSurface;
      icon = Icons.radio_button_unchecked_rounded;
    }

    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(icon, color: foreground, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.text,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (highlightBest) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: semantic.success,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'التصرف الأصدق',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: semantic.onSuccess,
                            ),
                          ),
                        ),
                      ],
                    ],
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

class _FeedbackCard extends StatelessWidget {
  final ScenarioOption option;

  const _FeedbackCard({required this.option});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final correct = option.isBest;
    final background =
        correct ? semantic.successContainer : scheme.errorContainer;
    final foreground =
        correct ? semantic.onSuccessContainer : scheme.onErrorContainer;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            correct
                ? Icons.volunteer_activism_rounded
                : Icons.lightbulb_outline_rounded,
            color: foreground,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  correct ? 'تصرف صادق' : 'تأمل قليلًا',
                  style:
                      theme.textTheme.titleSmall?.copyWith(color: foreground),
                ),
                const SizedBox(height: 4),
                Text(
                  option.feedback,
                  style:
                      theme.textTheme.bodyMedium?.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  final List<bool> results;
  final int score;
  final int total;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  const _ResultView({
    required this.results,
    required this.score,
    required this.total,
    required this.onRetry,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = AppSemanticColors.of(context);
    final perfect = score == total;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(28),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Column(
        children: [
          TonalIcon(
            icon: perfect ? Icons.emoji_events_rounded : Icons.favorite_rounded,
            background:
                perfect ? semantic.successContainer : scheme.primaryContainer,
            foreground: perfect
                ? semantic.onSuccessContainer
                : scheme.onPrimaryContainer,
            size: 76,
          ),
          const SizedBox(height: 18),
          Text(
            perfect ? 'قلبك أمين' : 'بداية جميلة',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'اخترت التصرف الأصدق في $score من $total مواقف.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < results.length; i++)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: results[i]
                        ? semantic.successContainer
                        : scheme.errorContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        results[i]
                            ? Icons.check_circle_rounded
                            : Icons.refresh_rounded,
                        size: 17,
                        color: results[i]
                            ? semantic.onSuccessContainer
                            : scheme.onErrorContainer,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'الموقف ${i + 1}: ${results[i] ? 'أصبت' : 'راجع'}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: results[i]
                              ? semantic.onSuccessContainer
                              : scheme.onErrorContainer,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('أعد المحاولة'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onBack,
              child: const Text('العودة إلى أمانة ووفاء'),
            ),
          ),
        ],
      ),
    );
  }
}
