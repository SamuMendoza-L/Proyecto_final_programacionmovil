import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/finance_debt.dart';
import '../../domain/entities/finance_transaction.dart';
import '../../domain/repositories/finance_repository.dart';

class FirestoreFinanceRepository implements FinanceRepository {
  FirestoreFinanceRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _transactions(String userId) =>
      _firestore.collection('users').doc(userId).collection('transactions');

  CollectionReference<Map<String, dynamic>> _debts(String userId) =>
      _firestore.collection('users').doc(userId).collection('debts');

  @override
  Stream<List<FinanceTransaction>> watchTransactions(String userId) =>
      _transactions(userId)
          .orderBy('occurredAt', descending: true)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => _transactionFromMap(doc.id, doc.data()))
                .toList(growable: false),
          );

  @override
  Future<void> addTransaction(
    String userId, {
    required TransactionKind kind,
    required double amount,
    required String category,
    required String description,
    required DateTime occurredAt,
  }) async {
    if (amount <= 0 || !amount.isFinite) {
      throw ArgumentError.value(amount, 'amount', 'Debe ser mayor que cero.');
    }
    await _transactions(userId).add({
      'kind': kind.name,
      'amount': amount,
      'currency': 'COP',
      'category': category.trim(),
      'description': description.trim(),
      'occurredAt': Timestamp.fromDate(occurredAt),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Stream<List<FinanceDebt>> watchDebts(String userId) =>
      _debts(userId)
          .orderBy('dueDate')
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => _debtFromMap(doc.id, doc.data()))
                .toList(growable: false),
          );

  @override
  Future<void> addDebt(
    String userId, {
    required String title,
    required double amount,
    required DateTime dueDate,
    required String description,
  }) async {
    if (amount <= 0 || !amount.isFinite) {
      throw ArgumentError.value(amount, 'amount', 'Debe ser mayor que cero.');
    }
    await _debts(userId).add({
      'title': title.trim(),
      'amount': amount,
      'currency': 'COP',
      'dueDate': Timestamp.fromDate(dueDate),
      'description': description.trim(),
      'status': 'active',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  FinanceTransaction _transactionFromMap(
    String id,
    Map<String, dynamic> data,
  ) => FinanceTransaction(
    id: id,
    kind: data['kind'] == 'income'
        ? TransactionKind.income
        : TransactionKind.expense,
    amount: (data['amount'] as num).toDouble(),
    category: data['category'] as String? ?? '',
    description: data['description'] as String? ?? '',
    occurredAt: (data['occurredAt'] as Timestamp).toDate(),
  );

  FinanceDebt _debtFromMap(String id, Map<String, dynamic> data) => FinanceDebt(
    id: id,
    title: data['title'] as String? ?? '',
    amount: (data['amount'] as num).toDouble(),
    dueDate: (data['dueDate'] as Timestamp).toDate(),
    description: data['description'] as String? ?? '',
    status: data['status'] as String? ?? 'active',
  );
}
