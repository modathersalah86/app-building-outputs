import 'package:flutter/material.dart';

enum MemorialKind { martyr, army }

extension MemorialKindDetails on MemorialKind {
  String get shortLabel => switch (this) {
        MemorialKind.martyr => 'شهيد',
        MemorialKind.army => 'جيش',
      };

  String get label => switch (this) {
        MemorialKind.martyr => 'شهيد',
        MemorialKind.army => 'من ذاكرة الجيش',
      };

  String get filterLabel => switch (this) {
        MemorialKind.martyr => 'شهداء',
        MemorialKind.army => 'جيش',
      };

  IconData get icon => switch (this) {
        MemorialKind.martyr => Icons.shield_rounded,
        MemorialKind.army => Icons.flag_rounded,
      };

  String get rankLabel => switch (this) {
        MemorialKind.martyr => 'الرتبة',
        MemorialKind.army => 'النوع',
      };

  String get dateFieldLabel => switch (this) {
        MemorialKind.martyr => 'الذكرى',
        MemorialKind.army => 'السياق',
      };
}

enum ArtMotif { sunrise, dunes, river, night, peaks, rays }

class ArtPalette {
  final Color start;
  final Color end;
  final Color accent;

  const ArtPalette({
    required this.start,
    required this.end,
    required this.accent,
  });
}

class MemorialItem {
  final String id;
  final String title;
  final String tag;
  final String unit;
  final String region;
  final String dateLabel;
  final String story;
  final String quote;
  final MemorialKind kind;
  final IconData emblemIcon;
  final ArtPalette palette;
  final ArtMotif motif;
  final int artSeed;
  final bool isFeatured;

  const MemorialItem({
    required this.id,
    required this.title,
    required this.tag,
    required this.unit,
    required this.region,
    required this.dateLabel,
    required this.story,
    required this.quote,
    required this.kind,
    required this.emblemIcon,
    required this.palette,
    required this.motif,
    required this.artSeed,
    this.isFeatured = false,
  });

  String get searchableText =>
      '$title $tag $unit $region $dateLabel $story $quote ${kind.label}';
}
