class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.pinned = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool pinned;

  Note copyWith({bool? pinned}) {
    return Note(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      pinned: pinned ?? this.pinned,
    );
  }
}
