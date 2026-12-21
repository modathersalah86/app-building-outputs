import 'package:flutter/material.dart';

import '../theme.dart';

class EmojiAvatar extends StatelessWidget {
  const EmojiAvatar({
    super.key,
    required this.emoji,
    required this.colorIndex,
    this.size = 46,
  });

  final String emoji;
  final int colorIndex;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color accent = AppColors.habitAccent(colorIndex);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: accent.withValues(alpha: isDark ? 0.3 : 0.14),
          shape: BoxShape.circle,
          border: Border.all(
            color: accent.withValues(alpha: isDark ? 0.5 : 0.25),
          ),
        ),
        child: Text(
          emoji,
          style: TextStyle(fontSize: size * 0.46),
        ),
      ),
    );
  }
}
