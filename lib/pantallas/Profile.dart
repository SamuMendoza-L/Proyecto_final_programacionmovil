import 'package:flutter/material.dart';

import '../domain/entities/flow_cash_user.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/user_preferences_repository.dart';
import 'account_settings.dart';
import 'preferences_settings.dart';
import 'security_settings.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    required this.currentUser,
    required this.authRepository,
    required this.preferencesRepository,
    required this.onSignOut,
    super.key,
  });

  final FlowCashUser currentUser;
  final AuthRepository authRepository;
  final UserPreferencesRepository preferencesRepository;
  final Future<void> Function() onSignOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String _displayName = widget.currentUser.displayName;

  static const Color fondo = Color(0xFF0D1322);
  static const Color tarjeta = Color(0xFF1A1F2F);
  static const Color tarjetaOscura = Color(0xFF24293A);
  static const Color secundario = Color(0xFFC0C6DD);
  static const Color verde = Color(0xFFB2F722);

  @override
  Widget build(BuildContext context) {
    final initials = _displayName
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((part) => part.isEmpty ? '' : part[0])
        .join()
        .toUpperCase();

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
          'Mi perfil',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 12, 28, 32),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: tarjeta,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: tarjetaOscura,
                        shape: BoxShape.circle,
                        border: Border.all(color: verde, width: 3),
                      ),
                      child: Text(
                        initials,
                        style: TextStyle(
                          color: verde,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _displayName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.currentUser.email,
                      style: TextStyle(color: secundario, fontSize: 15),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: tarjetaOscura,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        widget.currentUser.role.label,
                        style: TextStyle(
                          color: verde,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              _tarjetaOpcion(
                icono: Icons.person_outline,
                titulo: 'Cuenta',
                descripcion: 'Información personal y cuenta vinculada',
                onTap: _openAccount,
              ),
              const SizedBox(height: 14),
              _tarjetaOpcion(
                icono: Icons.shield_outlined,
                titulo: 'Seguridad',
                descripcion: 'Contraseña y privacidad de tu cuenta',
                onTap: _openSecurity,
              ),
              const SizedBox(height: 14),
              _tarjetaOpcion(
                icono: Icons.tune,
                titulo: 'Preferencias',
                descripcion: 'Notificaciones y configuración de la app',
                onTap: _openPreferences,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: widget.onSignOut,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A242C),
                    foregroundColor: const Color(0xFFFFB4AB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout),
                      SizedBox(width: 10),
                      Text(
                        'Cerrar sesión',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tarjetaOpcion({
    required IconData icono,
    required String titulo,
    required String descripcion,
    required VoidCallback onTap,
  }) {
    return Card(
      color: tarjeta,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: tarjetaOscura,
                  shape: BoxShape.circle,
                ),
                child: Icon(icono, color: verde),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      descripcion,
                      style: const TextStyle(color: secundario, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: secundario),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openAccount() async {
    final updatedName = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => AccountSettingsScreen(
          currentUser: widget.currentUser,
          authRepository: widget.authRepository,
        ),
      ),
    );
    if (updatedName != null && mounted) {
      setState(() => _displayName = updatedName);
    }
  }

  void _openSecurity() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => SecuritySettingsScreen(
          email: widget.currentUser.email,
          authRepository: widget.authRepository,
        ),
      ),
    );
  }

  void _openPreferences() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            PreferencesSettingsScreen(repository: widget.preferencesRepository),
      ),
    );
  }
}
