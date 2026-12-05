import 'package:flutter/material.dart';

import '../domain/repositories/auth_repository.dart';

class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({
    required this.email,
    required this.authRepository,
    super.key,
  });

  final String email;
  final AuthRepository authRepository;

  @override
  State<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  static const Color fondo = Color(0xFF0D1322);
  static const Color tarjeta = Color(0xFF1A1F2F);
  static const Color secundario = Color(0xFFC0C6DD);
  static const Color verde = Color(0xFFB2F722);
  bool _sending = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: fondo,
    appBar: AppBar(
      backgroundColor: fondo,
      title: const Text('Seguridad', style: TextStyle(color: Colors.white)),
      iconTheme: const IconThemeData(color: secundario),
    ),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: tarjeta,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.shield_outlined, color: verde, size: 34),
              SizedBox(height: 14),
              Text(
                'Protege tu cuenta',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Puedes solicitar un enlace seguro para restablecer tu contraseña.',
                style: TextStyle(color: secundario),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Correo de la cuenta: ${widget.email}',
          style: const TextStyle(color: secundario),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: _sending ? null : _sendResetEmail,
          icon: _sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.mark_email_read_outlined),
          label: const Text('Enviar enlace para cambiar contraseña'),
        ),
      ],
    ),
  );

  Future<void> _sendResetEmail() async {
    setState(() => _sending = true);
    try {
      await widget.authRepository.sendPasswordResetEmail(widget.email);
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Enviamos el enlace a ${widget.email}.')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo enviar el correo. Inténtalo de nuevo.'),
        ),
      );
    }
  }
}
