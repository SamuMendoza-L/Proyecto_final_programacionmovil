import 'package:flutter/material.dart';

import '../domain/entities/flow_cash_user.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/finance_repository.dart';
import '../domain/repositories/user_preferences_repository.dart';
import 'Dashboard.dart';
import 'Login.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    required this.repository,
    required this.financeRepository,
    required this.preferencesRepository,
    super.key,
  });

  final AuthRepository repository;
  final FinanceRepository financeRepository;
  final UserPreferencesRepository preferencesRepository;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  int _streamRevision = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<FlowCashUser?>(
      key: ValueKey(_streamRevision),
      stream: widget.repository.userChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF0D1322),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFFB2F722)),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: const Color(0xFF0D1322),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, color: Colors.orange, size: 40),
                    const SizedBox(height: 16),
                    const Text(
                      'No pudimos cargar tu perfil. Revisa tu conexión y las reglas de Firestore.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => setState(() => _streamRevision++),
                      child: const Text('Reintentar'),
                    ),
                    TextButton(
                      onPressed: widget.repository.signOut,
                      child: const Text('Cerrar sesión'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final user = snapshot.data;
        if (user == null) return LoginScreen(repository: widget.repository);
        return DashboardScreen(
          currentUser: user,
          onSignOut: widget.repository.signOut,
          financeRepository: widget.financeRepository,
          authRepository: widget.repository,
          preferencesRepository: widget.preferencesRepository,
        );
      },
    );
  }
}
