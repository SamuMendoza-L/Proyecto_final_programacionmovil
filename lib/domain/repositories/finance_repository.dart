import '../entities/finance_debt.dart';
import '../entities/finance_transaction.dart';

abstract interface class FinanceRepository {
  Stream<List<FinanceTransaction>> watchTransactions(String userId);

  Future<void> addTransaction(
    String userId, {
    required TransactionKind kind,
    required double amount,
    required String category,
    required String description,
    required DateTime occurredAt,
  });

  Stream<List<FinanceDebt>> watchDebts(String userId);

  Future<void> addDebt(
    String userId, {
    required String title,
    required double amount,
    required DateTime dueDate,
    required String description,
  });
}
