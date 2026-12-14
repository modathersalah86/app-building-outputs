import 'package:flutter/material.dart';

import '../models.dart';
import '../utils.dart';
import 'stat_row.dart';

class SessionSummaryCard extends StatelessWidget {
  const SessionSummaryCard({super.key, required this.workout, this.onEditName});

  final Workout workout;
  final VoidCallback? onEditName;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme text = theme.textTheme;
    final Color onHero = scheme.onPrimary;
    final int totalSets = workout.totalSets;
    final int doneSets = workout.completedSets;
    final double progress = totalSets == 0 ? 0 : doneSets / totalSets;
    final bool finished = workout.isFinished;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            scheme.primary,
            Color.lerp(scheme.primary, scheme.tertiary, 0.8) ?? scheme.tertiary,
          ],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      finished ? 'FINISHED SESSION' : 'CURRENT SESSION',
                      style: text.labelSmall?.copyWith(
                        color: onHero.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      workout.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.headlineSmall?.copyWith(
                        color: onHero,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      finished
                          ? '${formatDate(workout.startedAt)} · ${formatWorkoutTime(workout)}'
                          : '${formatDate(workout.startedAt)} · Started ${formatTime(workout.startedAt)}',
                      style: text.bodySmall?.copyWith(
                        color: onHero.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (onEditName != null) ...<Widget>[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Rename workout',
                  onPressed: onEditName,
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  style: IconButton.styleFrom(
                    foregroundColor: onHero,
                    backgroundColor: onHero.withValues(alpha: 0.16),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          StatRow(
            foreground: onHero,
            items: <StatItem>[
              StatItem(value: '${workout.exerciseCount}', label: 'Exercises'),
              StatItem(value: '$doneSets/$totalSets', label: 'Sets done'),
              StatItem(value: formatInt(workout.totalReps), label: 'Reps'),
              StatItem(value: formatVolume(workout.totalVolume), label: 'Volume (kg)'),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Text(
                totalSets == 0
                    ? 'No sets yet'
                    : '$doneSets of $totalSets ${plural(totalSets, 'set')} done',
                style: text.bodySmall?.copyWith(
                  color: onHero.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (totalSets > 0)
                Text(
                  '${(progress * 100).round()}%',
                  style: text.bodySmall?.copyWith(
                    color: onHero,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              color: onHero,
              backgroundColor: onHero.withValues(alpha: 0.22),
            ),
          ),
        ],
      ),
    );
  }
}
