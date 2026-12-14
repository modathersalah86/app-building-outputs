class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amountCents,
    required this.categoryId,
    required this.date,
  });

  final String id;
  final String title;
  final int amountCents;
  final String categoryId;
  final DateTime date;
}
