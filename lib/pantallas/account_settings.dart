import 'package:flutter/material.dart';

import '../domain/entities/flow_cash_user.dart';
import '../domain/repositories/auth_repository.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({
    required this.currentUser,
    required this.authRepository,
    super.key,
  });

  final FlowCashUser currentUser;
  final AuthRepository authRepository;

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  static const Color fondo = Color(0xFF0D1322);
  static const Color tarjeta = Color(0xFF1A1F2F);
  static const Color secundario = Color(0xFFC0C6DD);
  static const Color verde = Color(0xFFB2F722);

  late final TextEditingController _nameController = TextEditingController(
    text: widget.currentUser.displayName,
  );
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: fondo,
    appBar: AppBar(
      backgroundColor: fondo,
      title: const Text('Cuenta', style: TextStyle(color: Colors.white)),
      iconTheme: const IconThemeData(color: secundario),
    ),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Información personal',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        _infoCard('Correo vinculado', widget.currentUser.email),
        const SizedBox(height: 14),
        _infoCard('Rol', widget.currentUser.role.label),
        const SizedBox(height: 22),
        TextField(
          controller: _nameController,
          enabled: !_saving,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Nombre para mostrar',
            labelStyle: TextStyle(color: secundario),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: secundario),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: verde),
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _saving ? null : _saveName,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          label: const Text('Guardar nombre'),
        ),
      ],
    ),
  );

  Widget _infoCard(String label, String value) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: tarjeta,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: secundario, fontSize: 13)),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ],
    ),
  );

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _message('El nombre no puede quedar vacío.');
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.authRepository.updateDisplayName(name);
      if (mounted) Navigator.pop(context, name);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _message('No se pudo actualizar el nombre. Revisa tu conexión.');
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
