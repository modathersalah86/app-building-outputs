import 'package:flutter/material.dart';

class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
    required this.decreaseTooltip,
    required this.increaseTooltip,
    this.expanded = false,
    this.compact = false,
    this.valueWidth = 36,
  });

  final String value;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final String decreaseTooltip;
  final String increaseTooltip;
  final bool expanded;
  final bool compact;
  final double valueWidth;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final double buttonWidth = compact ? 28 : 34;
    final double buttonHeight = compact ? 30 : 40;
    final double iconSize = compact ? 16 : 18;

    Widget button({
      required IconData icon,
      required String tooltip,
      required VoidCallback onPressed,
    }) {
      return IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: iconSize),
        padding: EdgeInsets.zero,
        constraints: BoxConstraints.tightFor(
          width: buttonWidth,
          height: buttonHeight,
        ),
        style: IconButton.styleFrom(
          foregroundColor: scheme.onSurfaceVariant,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      );
    }

    final TextStyle? valueStyle =
        (compact ? theme.textTheme.titleSmall : theme.textTheme.titleMedium)
            ?.copyWith(fontWeight: FontWeight.w700);

    final Widget valueText = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(value, maxLines: 1, style: valueStyle),
    );

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(compact ? 10 : 14),
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: <Widget>[
          button(
            icon: Icons.remove_rounded,
            tooltip: decreaseTooltip,
            onPressed: onDecrease,
          ),
          if (expanded)
            Expanded(child: Center(child: valueText))
          else
            SizedBox(width: valueWidth, child: Center(child: valueText)),
          button(
            icon: Icons.add_rounded,
            tooltip: increaseTooltip,
            onPressed: onIncrease,
          ),
        ],
      ),
    );
  }
}
