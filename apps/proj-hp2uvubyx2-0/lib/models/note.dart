class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.pinned = false,
    this.trashed = false,
  });

  final String id;
  String title;
  String body;
  final DateTime createdAt;
  DateTime updatedAt;
  bool pinned;
  bool trashed;

  String get displayTitle {
    final trimmed = title.trim();
    return trimmed.isEmpty ? 'Untitled note' : trimmed;
  }

  String get preview => body.replaceAll(RegExp(r'\s+'), ' ').trim();

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return title.toLowerCase().contains(needle) ||
        body.toLowerCase().contains(needle);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'pinned': pinned,
        'trashed': trashed,
      };

  factory Note.fromJson(Map<String, dynamic> json) {
    final created = DateTime.tryParse(json['createdAt'] as String? ?? '');
    final updated = DateTime.tryParse(json['updatedAt'] as String? ?? '');
    final now = DateTime.now();
    return Note(
      id: json['id'] as String? ?? '${now.microsecondsSinceEpoch}',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      createdAt: created ?? now,
      updatedAt: updated ?? created ?? now,
      pinned: json['pinned'] as bool? ?? false,
      trashed: json['trashed'] as bool? ?? false,
    );
  }
}
