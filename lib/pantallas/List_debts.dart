import 'package:flutter/material.dart';

import '../domain/entities/finance_debt.dart';
import '../domain/repositories/finance_repository.dart';
import 'Debt_details.dart';

class ListDebtsScreen extends StatefulWidget {
  const ListDebtsScreen({
    required this.userId,
    required this.repository,
    super.key,
  });

  final String userId;
  final FinanceRepository repository;

  @override
  State<ListDebtsScreen> createState() => _ListDebtsScreenState();
}

class _ListDebtsScreenState extends State<ListDebtsScreen> {
  static const Color fondo = Color(0xFF0D1322);
  static const Color tarjeta = Color(0xFF1A1F2F);
  static const Color secundario = Color(0xFFC0C6DD);
  static const Color verde = Color(0xFFB2F722);
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      appBar: AppBar(
        backgroundColor: fondo,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: secundario),
        ),
        title: const Text(
          'FlowCash',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Agregar deuda',
            onPressed: _showAddDebtDialog,
            icon: const Icon(Icons.add_circle_outline, color: verde),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 18),
            child: Center(
              child: Text(
                'F.',
                style: TextStyle(
                  color: verde,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<FinanceDebt>>(
        stream: widget.repository.watchDebts(widget.userId),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _messageState(
              icon: Icons.cloud_off,
              message: 'No pudimos cargar tus deudas. Revisa tu conexión.',
              action: TextButton(
                onPressed: () => setState(() {}),
                child: const Text('Reintentar'),
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: verde));
          }

          final debts = snapshot.data ?? const <FinanceDebt>[];
          final filtered = debts
              .where((debt) => debt.title.toLowerCase().contains(_query))
              .toList(growable: false);
          final total = debts
              .where((debt) => debt.status == 'active')
              .fold<double>(0, (sum, debt) => sum + debt.amount);

          return ListView(
            padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
            children: [
              const Text(
                'Mis deudas',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Total pendiente: ${_money(total)}',
                style: const TextStyle(color: secundario, fontSize: 17),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _searchController,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: tarjeta,
                  prefixIcon: const Icon(Icons.search, color: secundario),
                  hintText: 'Buscar deudas...',
                  hintStyle: const TextStyle(color: Color(0xFF8B94AA)),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Icon(Icons.circle, color: verde, size: 11),
                  const SizedBox(width: 10),
                  const Text(
                    'Compromisos activos',
                    style: TextStyle(color: secundario, fontSize: 16),
                  ),
                  const Spacer(),
                  Text(
                    '${filtered.length} ${filtered.length == 1 ? 'deuda' : 'deudas'}',
                    style: const TextStyle(color: secundario, fontSize: 15),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                _emptyState(
                  message: debts.isEmpty
                      ? 'Aún no tienes deudas registradas.'
                      : 'No hay deudas que coincidan con la búsqueda.',
                )
              else
                ...filtered.map(_debtCard),
            ],
          );
        },
      ),
    );
  }

  Widget _debtCard(FinanceDebt debt) => Card(
    color: tarjeta,
    margin: const EdgeInsets.only(bottom: 16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    child: ListTile(
      contentPadding: const EdgeInsets.all(20),
      leading: const CircleAvatar(
        backgroundColor: Color(0xFF24293A),
        child: Icon(Icons.payments_outlined, color: verde),
      ),
      title: Text(
        debt.title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 9),
        child: Text(
          'Pendiente: ${_money(debt.amount)}\nFecha límite: ${_date(debt.dueDate)}',
          style: const TextStyle(color: secundario, fontSize: 15, height: 1.55),
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: secundario, size: 30),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetalleDeudaScreen(
            titulo: debt.title,
            monto: _money(debt.amount).replaceFirst('\$', ''),
            fecha: _date(debt.dueDate),
          ),
        ),
      ),
    ),
  );

  Future<void> _showAddDebtDialog() async {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();
    var dueDate = DateTime.now();
    var saving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: tarjeta,
          title: const Text(
            'Nueva deuda',
            style: TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dialogField(titleController, 'Nombre de la deuda'),
                _dialogField(
                  amountController,
                  'Monto en COP',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                _dialogField(descriptionController, 'Descripción (opcional)'),
                TextButton.icon(
                  onPressed: () async {
                    final selected = await showDatePicker(
                      context: context,
                      initialDate: dueDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (selected != null)
                      setDialogState(() => dueDate = selected);
                  },
                  icon: const Icon(Icons.calendar_today, color: verde),
                  label: Text(
                    'Vence: ${_date(dueDate)}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final amount = double.tryParse(
                        amountController.text.replaceAll(',', '').trim(),
                      );
                      if (titleController.text.trim().isEmpty ||
                          amount == null ||
                          amount <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Escribe un nombre y un monto mayor que cero.',
                            ),
                          ),
                        );
                        return;
                      }
                      setDialogState(() => saving = true);
                      try {
                        await widget.repository.addDebt(
                          widget.userId,
                          title: titleController.text,
                          amount: amount,
                          dueDate: dueDate,
                          description: descriptionController.text,
                        );
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                      } catch (_) {
                        setDialogState(() => saving = false);
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'No se pudo guardar la deuda. Revisa tu conexión.',
                              ),
                            ),
                          );
                        }
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    titleController.dispose();
    amountController.dispose();
    descriptionController.dispose();
  }

  Widget _dialogField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: secundario),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: secundario),
        ),
      ),
    ),
  );

  Widget _messageState({
    required IconData icon,
    required String message,
    Widget? action,
  }) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: secundario, size: 44),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: secundario),
          ),
          if (action != null) action,
        ],
      ),
    ),
  );

  Widget _emptyState({required String message}) => Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: tarjeta,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(color: secundario),
    ),
  );

  static String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  static String _money(double value) => '\$${value.toStringAsFixed(2)} COP';
}
