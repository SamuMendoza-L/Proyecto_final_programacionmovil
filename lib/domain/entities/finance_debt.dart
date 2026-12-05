class FinanceDebt {
  const FinanceDebt({
    required this.id,
    required this.title,
    required this.amount,
    required this.dueDate,
    required this.description,
    required this.status,
  });

  final String id;
  final String title;
  final double amount;
  final DateTime dueDate;
  final String description;
  final String status;
}
