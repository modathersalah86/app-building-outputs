import 'package:flutter/material.dart';

import '../utils/date_format.dart';

class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({super.key, required this.days, required this.rates});

  final List<DateTime> days;
  final List<double> rates;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      height: 176,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < days.length; i += 1)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Semantics(
                  label:
                      '${weekdayName(days[i])}: ${(rates[i] * 100).round()} percent complete',
                  excludeSemantics: true,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${(rates[i] * 100).round()}%',
                          maxLines: 1,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TweenAnimationBuilder<double>(
                        tween:
                            Tween<double>(begin: 0, end: rates[i].clamp(0, 1)),
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 550),
                        curve: Curves.easeOutCubic,
                        builder: (context, animated, _) {
                          return Container(
                            height: 10 + animated * 88,
                            decoration: BoxDecoration(
                              color: i == days.length - 1
                                  ? scheme.primary
                                  : scheme.primary.withValues(alpha: 0.38),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        weekdayInitial(days[i]),
                        maxLines: 1,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: i == days.length - 1
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: i == days.length - 1
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
