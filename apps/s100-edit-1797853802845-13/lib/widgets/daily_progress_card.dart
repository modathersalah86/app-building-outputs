import 'package:flutter/material.dart';

import '../state/habit_store.dart';

class DailyProgressCard extends StatelessWidget {
  const DailyProgressCard({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final int done = store.completedToday;
    final int total = store.totalHabits;
    final double progress = store.todayProgress;

    final String message;
    if (total == 0) {
      message = 'Add a small habit to begin your daily rhythm.';
    } else if (done == total) {
      message = 'Every box is checked. Enjoy the rest of your day.';
    } else if (done == 0) {
      message = 'A fresh start. Pick one small win to begin.';
    } else {
      message = '${total - done} to go. Keep the rhythm gentle.';
    }

    final Color muted = scheme.onPrimaryContainer.withValues(alpha: 0.82);
    final Color track = scheme.onPrimaryContainer.withValues(alpha: 0.14);

    Widget buildRing(double size) {
      return SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double value, Widget? child) {
            return Stack(
              alignment: Alignment.center,
              children: <Widget>[
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 10,
                    color: scheme.primary,
                    backgroundColor: track,
                  ),
                ),
                Text(
                  '${(value * 100).round()}%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            );
          },
        ),
      );
    }

    Widget buildHeading({required bool compact}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            "Today's rhythm",
            style: theme.textTheme.labelLarge?.copyWith(
              color: scheme.onPrimaryContainer.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            total == 0 ? 'No habits yet' : '$done of $total complete',
            style: (compact
                    ? theme.textTheme.titleMedium
                    : theme.textTheme.titleLarge)
                ?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }

    Widget buildMessage() {
      return Text(
        message,
        style: theme.textTheme.bodyMedium?.copyWith(color: muted),
      );
    }

    Widget buildBar() {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          color: scheme.primary,
          backgroundColor: track,
        ),
      );
    }

    return Semantics(
      container: true,
      label: 'Today progress: $done of $total habits complete',
      child: ExcludeSemantics(
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: scheme.primaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                if (constraints.maxWidth < 300) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          buildRing(84),
                          const SizedBox(width: 16),
                          Expanded(child: buildHeading(compact: true)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      buildMessage(),
                      const SizedBox(height: 14),
                      buildBar(),
                    ],
                  );
                }

                return Row(
                  children: <Widget>[
                    buildRing(96),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          buildHeading(compact: false),
                          const SizedBox(height: 8),
                          buildMessage(),
                          const SizedBox(height: 14),
                          buildBar(),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
