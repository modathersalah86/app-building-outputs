import 'package:flutter/material.dart';

import '../models/note.dart';
import '../theme/tag_palette.dart';

class TagChip extends StatelessWidget {
  const TagChip({super.key, required this.tag, this.compact = false});

  final NoteTag tag;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = tagColorsFor(tag, theme.brightness);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 11,
        vertical: compact ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            tag.icon,
            size: compact ? 15 : 16,
            color: colors.foreground,
          ),
          const SizedBox(width: 6),
          Text(
            tag.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
