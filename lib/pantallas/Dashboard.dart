import 'package:flutter/material.dart';

import '../domain/entities/finance_debt.dart';
import '../domain/entities/finance_transaction.dart';
import '../domain/entities/flow_cash_user.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/finance_repository.dart';
import '../domain/repositories/user_preferences_repository.dart';
import 'List_debts.dart';
import 'Profile.dart';
import 'Record_expense.dart';
import 'Record_income.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.currentUser,
    required this.onSignOut,
    required this.financeRepository,
    required this.authRepository,
    required this.preferencesRepository,
    super.key,
  });

  final FlowCashUser currentUser;
  final Future<void> Function() onSignOut;
  final FinanceRepository financeRepository;
  final AuthRepository authRepository;
  final UserPreferencesRepository preferencesRepository;

  static const Color fondo = Color(0xFF0D1322);
  static const Color tarjeta = Color(0xFF1A1F2F);
  static const Color tarjetaOscura = Color(0xFF161B2B);
  static const Color secundario = Color(0xFFC0C6DD);
  static const Color verde = Color(0xFFB2F722);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: fondo,
        elevation: 0,
        toolbarHeight: 74,
        title: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: verde,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.account_balance_wallet_outlined,
                color: fondo,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'FlowCash',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none, color: secundario),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfileScreen(
                    currentUser: currentUser,
                    authRepository: authRepository,
                    preferencesRepository: preferencesRepository,
                    onSignOut: onSignOut,
                  ),
                ),
              );
            },
            icon: Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFF24293A),
                shape: BoxShape.circle,
              ),
              child: const Text(
                'F.',
                style: TextStyle(
                  color: verde,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 10, 28, 24),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'Bienvenida de nuevo, ${currentUser.displayName}',
                    style: TextStyle(color: secundario, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              const Row(
                children: [
                  Text(
                    'Resumen financiero',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              _tarjetaDisponible(),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: _accesoRapido(
                      icono: Icons.north_east,
                      titulo: 'Agregar\ningreso',
                      colorIcono: verde,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RecordIncomeScreen(
                              userId: currentUser.uid,
                              repository: financeRepository,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _accesoRapido(
                      icono: Icons.south_east,
                      titulo: 'Agregar\ngasto',
                      colorIcono: secundario,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RecordExpenseScreen(
                              userId: currentUser.uid,
                              repository: financeRepository,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _accesoRapido(
                      icono: Icons.credit_card,
                      titulo: 'Ver\ndeudas',
                      colorIcono: secundario,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ListDebtsScreen(
                              userId: currentUser.uid,
                              repository: financeRepository,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 34),
              _tituloSeccion('Próximo pago', 'Deudas'),
              const SizedBox(height: 14),
              _proximoPago(),
              const SizedBox(height: 30),
              _tituloSeccion('Actividad reciente', 'Últimos movimientos'),
              const SizedBox(height: 14),
              _actividadReciente(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: tarjeta,
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        selectedItemColor: verde,
        unselectedItemColor: secundario,
        onTap: (indice) {
          if (indice == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RecordIncomeScreen(
                  userId: currentUser.uid,
                  repository: financeRepository,
                ),
              ),
            );
          }
          if (indice == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ListDebtsScreen(
                  userId: currentUser.uid,
                  repository: financeRepository,
                ),
              ),
            );
          }
          if (indice == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProfileScreen(
                  currentUser: currentUser,
                  authRepository: authRepository,
                  preferencesRepository: preferencesRepository,
                  onSignOut: onSignOut,
                ),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Ingreso',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Deudas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  Widget _tarjetaDisponible() => StreamBuilder<List<FinanceTransaction>>(
    stream: financeRepository.watchTransactions(currentUser.uid),
    builder: (context, transactionSnapshot) {
      if (transactionSnapshot.hasError) {
        return _summaryMessage('No se pudo cargar el resumen financiero.');
      }
      if (!transactionSnapshot.hasData) {
        return const SizedBox(
          height: 180,
          child: Center(child: CircularProgressIndicator(color: verde)),
        );
      }
      return StreamBuilder<List<FinanceDebt>>(
        stream: financeRepository.watchDebts(currentUser.uid),
        builder: (context, debtSnapshot) {
          if (debtSnapshot.hasError) {
            return _summaryMessage('No se pudo cargar el resumen de deudas.');
          }
          if (!debtSnapshot.hasData) {
            return const SizedBox(
              height: 180,
              child: Center(child: CircularProgressIndicator(color: verde)),
            );
          }
          final transactions = transactionSnapshot.data!;
          final debts = debtSnapshot.data!.where(
            (debt) => debt.status == 'active',
          );
          final now = DateTime.now();
          final monthItems = transactions
              .where(
                (item) =>
                    item.occurredAt.year == now.year &&
                    item.occurredAt.month == now.month,
              )
              .toList();
          final income = _sumKind(monthItems, TransactionKind.income);
          final expense = _sumKind(monthItems, TransactionKind.expense);
          final available =
              _sumKind(transactions, TransactionKind.income) -
              _sumKind(transactions, TransactionKind.expense) -
              debts.fold<double>(0, (sum, debt) => sum + debt.amount);
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: tarjeta,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Disponible después de gastos y deudas',
                  style: TextStyle(color: secundario, fontSize: 15),
                ),
                const SizedBox(height: 14),
                Text(
                  _money(available),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 22),
                Container(height: 1, color: const Color(0xFF33394A)),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ingresos del mes\\n${_money(income)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Gastos del mes\\n${_money(expense)}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
  Widget _summaryMessage(String message) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: tarjeta,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Text(message, style: const TextStyle(color: secundario)),
  );

  double _sumKind(List<FinanceTransaction> items, TransactionKind kind) => items
      .where((item) => item.kind == kind)
      .fold<double>(0, (sum, item) => sum + item.amount);

  static String _money(double amount) => '\$${amount.toStringAsFixed(2)} COP';
  Widget _accesoRapido({
    required IconData icono,
    required String titulo,
    required Color colorIcono,
    required VoidCallback onPressed,
    String? aviso,
  }) {
    return Card(
      color: tarjeta,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: TextButton(
        onPressed: onPressed,
        child: Container(
          height: 110,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SizedBox(
                height: 18,
                child: Row(
                  children: [
                    const Expanded(child: SizedBox()),
                    if (aviso != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFB00020),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          aviso,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    const SizedBox(width: 6),
                  ],
                ),
              ),
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFF24293A),
                  shape: BoxShape.circle,
                ),
                child: Icon(icono, color: colorIcono),
              ),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tituloSeccion(String titulo, String accion) {
    return Row(
      children: [
        Text(
          titulo,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Expanded(child: SizedBox()),
        Text(
          accion,
          style: TextStyle(
            color: accion == 'Ver todo' ? verde : secundario,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _proximoPago() => StreamBuilder<List<FinanceDebt>>(
    stream: financeRepository.watchDebts(currentUser.uid),
    builder: (context, snapshot) {
      if (snapshot.hasError)
        return _summaryMessage('No se pudieron cargar los próximos pagos.');
      if (!snapshot.hasData)
        return const Center(child: CircularProgressIndicator(color: verde));
      final active = snapshot.data!
          .where((debt) => debt.status == 'active')
          .toList();
      if (active.isEmpty) return _summaryMessage('No tienes pagos pendientes.');
      final debt = active.first;
      return Card(
        color: tarjeta,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ListTile(
          contentPadding: const EdgeInsets.all(18),
          leading: const CircleAvatar(
            backgroundColor: Color(0xFF24293A),
            child: Icon(Icons.event_outlined, color: verde),
          ),
          title: Text(
            debt.title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            'Vence ${_date(debt.dueDate)}',
            style: const TextStyle(color: secundario),
          ),
          trailing: Text(
            _money(debt.amount),
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    },
  );

  Widget _actividadReciente() => StreamBuilder<List<FinanceTransaction>>(
    stream: financeRepository.watchTransactions(currentUser.uid),
    builder: (context, snapshot) {
      if (snapshot.hasError)
        return _summaryMessage('No se pudo cargar la actividad reciente.');
      if (!snapshot.hasData)
        return const Center(child: CircularProgressIndicator(color: verde));
      final transactions = snapshot.data!.take(3).toList();
      if (transactions.isEmpty)
        return _summaryMessage('Tus ingresos y gastos aparecerán aquí.');
      return Card(
        color: tarjeta,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              for (var index = 0; index < transactions.length; index++) ...[
                if (index > 0)
                  Container(height: 1, color: const Color(0xFF24293A)),
                _filaActividad(
                  transactions[index].kind == TransactionKind.income
                      ? Icons.south
                      : Icons.north,
                  transactions[index].category,
                  '${transactions[index].description.isEmpty ? 'Movimiento' : transactions[index].description} · ${_date(transactions[index].occurredAt)}',
                  '${transactions[index].kind == TransactionKind.income ? '+' : '-'}${_money(transactions[index].amount)}',
                  transactions[index].kind == TransactionKind.income
                      ? verde
                      : Colors.white,
                ),
              ],
            ],
          ),
        ),
      );
    },
  );

  static String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  Widget _filaActividad(
    IconData icono,
    String titulo,
    String detalle,
    String monto,
    Color colorMonto,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFF24293A),
              shape: BoxShape.circle,
            ),
            child: Icon(icono, color: secundario),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$titulo\n$detalle',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ),
          Text(
            monto,
            style: TextStyle(
              color: colorMonto,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
