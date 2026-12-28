import 'package:flutter/material.dart';

import '../models/note.dart';

class TagColors {
  const TagColors({
    required this.background,
    required this.foreground,
    required this.accent,
  });

  final Color background;
  final Color foreground;
  final Color accent;
}

final Map<String, TagColors> _tagColorCache = {};

TagColors tagColorsFor(NoteTag tag, Brightness brightness) {
  final key = '${tag.name}-${brightness.name}';
  return _tagColorCache.putIfAbsent(key, () {
    final scheme = ColorScheme.fromSeed(
      seedColor: tag.seedColor,
      brightness: brightness,
    );
    return TagColors(
      background: scheme.primaryContainer,
      foreground: scheme.onPrimaryContainer,
      accent: scheme.primary,
    );
  });
}
