import 'package:flutter/material.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.size,
    required this.color,
    required this.trackColor,
    required this.textColor,
    this.strokeWidth = 9,
    this.semanticLabel,
    this.semanticValue,
  });

  final double value;
  final double size;
  final Color color;
  final Color trackColor;
  final Color textColor;
  final double strokeWidth;
  final String? semanticLabel;
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final percentLabel = '${(clamped * 100).round()}%';
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      label: semanticLabel ?? 'Progress',
      value: semanticValue ?? percentLabel,
      child: ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: clamped),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, animatedValue, child) {
                  return SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: animatedValue,
                      strokeWidth: strokeWidth,
                      strokeCap: StrokeCap.round,
                      color: color,
                      backgroundColor: trackColor,
                    ),
                  );
                },
              ),
              Padding(
                padding: EdgeInsets.all(strokeWidth + 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    percentLabel,
                    style: textTheme.titleLarge?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
