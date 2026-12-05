enum TransactionKind { income, expense }

class FinanceTransaction {
  const FinanceTransaction({
    required this.id,
    required this.kind,
    required this.amount,
    required this.category,
    required this.description,
    required this.occurredAt,
  });

  final String id;
  final TransactionKind kind;
  final double amount;
  final String category;
  final String description;
  final DateTime occurredAt;
}
