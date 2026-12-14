class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final int id;
  final String title;
  final String body;
  final DateTime createdAt;

  bool get isEmpty => title.trim().isEmpty && body.trim().isEmpty;
}
