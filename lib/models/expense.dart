/// Expense model representing a single expense entry
class Expense {
  final String id;
  final String vendor;
  final double amount;
  final DateTime date;
  final String category;

  Expense({
    required this.id,
    required this.vendor,
    required this.amount,
    required this.date,
    required this.category,
  });
}

