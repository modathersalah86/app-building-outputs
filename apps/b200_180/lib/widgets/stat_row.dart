import 'package:flutter/material.dart';

class StatItem {
  const StatItem({required this.value, required this.label});

  final String value;
  final String label;
}

class StatRow extends StatelessWidget {
  const StatRow({
    super.key,
    required this.items,
    this.foreground,
    this.labelOpacity = 0.82,
  });

  final List<StatItem> items;
  final Color? foreground;
  final double labelOpacity;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color color = foreground ?? theme.colorScheme.onSurface;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final StatItem item in items)
          Expanded(
            child: Column(
              children: <Widget>[
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.value,
                    maxLines: 1,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: color.withValues(alpha: labelOpacity),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
