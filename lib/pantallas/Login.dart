import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../domain/repositories/auth_repository.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.repository, super.key});

  final AuthRepository repository;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const fondo = Color(0xFF0D1322);
  static const tarjeta = Color(0xFF1A1F2F);
  static const campo = Color(0xFF161B2B);
  static const textoSecundario = Color(0xFFC0C6DD);
  static const verde = Color(0xFFB2F722);

  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _ocultarContrasena = true;
  bool _creandoCuenta = false;
  bool _cargando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _cargando = true);
    try {
      if (_creandoCuenta) {
        await widget.repository.register(
          displayName: _nombreController.text,
          email: _correoController.text,
          password: _contrasenaController.text,
        );
      } else {
        await widget.repository.signIn(
          email: _correoController.text,
          password: _contrasenaController.text,
        );
      }
    } catch (error) {
      if (mounted) _showMessage(_messageFor(error));
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _sendPasswordReset() async {
    final email = _correoController.text.trim();
    if (!email.contains('@')) {
      _showMessage(
        'Escribe tu correo para enviarte el enlace de recuperación.',
      );
      return;
    }

    setState(() => _cargando = true);
    try {
      await widget.repository.sendPasswordResetEmail(email);
      if (mounted)
        _showMessage('Te enviamos un enlace para cambiar tu contraseña.');
    } catch (error) {
      if (mounted) _showMessage(_messageFor(error));
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  String _messageFor(Object error) {
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-email' => 'El correo no tiene un formato válido.',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'El correo o la contraseña no son correctos.',
        'email-already-in-use' => 'Ya existe una cuenta con ese correo.',
        'weak-password' => 'La contraseña debe tener al menos 6 caracteres.',
        'too-many-requests' =>
          'Hubo muchos intentos. Espera un momento y prueba de nuevo.',
        'network-request-failed' =>
          'No hay conexión. Revisa Internet e inténtalo otra vez.',
        _ => 'No se pudo completar la solicitud. Inténtalo de nuevo.',
      };
    }
    if (error is FirebaseException && error.code == 'permission-denied') {
      return 'La cuenta se creó, pero Firestore bloqueó el perfil. Revisa las reglas de seguridad.';
    }
    return 'No se pudo conectar con FlowCash. Revisa Internet e inténtalo otra vez.';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _validateName(String? value) {
    if (_creandoCuenta && (value == null || value.trim().isEmpty)) {
      return 'Escribe tu nombre.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      return 'Escribe un correo válido.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').length < 6) return 'Usa al menos 6 caracteres.';
    return null;
  }

  InputDecoration _decoration(String hint, {Widget? suffixIcon}) =>
      InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: textoSecundario),
        border: InputBorder.none,
        suffixIcon: suffixIcon,
        errorStyle: const TextStyle(height: 1.1),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fondo,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: tarjeta,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 64,
                          height: 64,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Color(0xFF24293A),
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            'F.',
                            style: TextStyle(
                              color: verde,
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'FlowCash',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _creandoCuenta
                            ? 'Crea tu cuenta para empezar.'
                            : 'Controla tus ingresos diarios.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: textoSecundario,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 32),
                      if (_creandoCuenta) ...[
                        _label('Nombre'),
                        const SizedBox(height: 8),
                        _inputBox(
                          icon: Icons.person_outline,
                          child: TextFormField(
                            controller: _nombreController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            style: const TextStyle(color: Colors.white),
                            decoration: _decoration('Tu nombre'),
                            validator: _validateName,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      _label('Correo electrónico'),
                      const SizedBox(height: 8),
                      _inputBox(
                        icon: Icons.mail_outline,
                        child: TextFormField(
                          controller: _correoController,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          textInputAction: TextInputAction.next,
                          style: const TextStyle(color: Colors.white),
                          decoration: _decoration('nombre@correo.com'),
                          validator: _validateEmail,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _label('Contraseña'),
                          const Spacer(),
                          if (!_creandoCuenta)
                            TextButton(
                              onPressed: _cargando ? null : _sendPasswordReset,
                              child: const Text(
                                '¿Olvidaste tu contraseña?',
                                style: TextStyle(
                                  color: verde,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _inputBox(
                        icon: Icons.lock_outline,
                        child: TextFormField(
                          controller: _contrasenaController,
                          obscureText: _ocultarContrasena,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          style: const TextStyle(color: Colors.white),
                          decoration: _decoration(
                            'Al menos 6 caracteres',
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _ocultarContrasena = !_ocultarContrasena,
                              ),
                              icon: Icon(
                                _ocultarContrasena
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: textoSecundario,
                              ),
                            ),
                          ),
                          validator: _validatePassword,
                        ),
                      ),
                      if (_creandoCuenta) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Tipo de cuenta: Freelancer',
                          style: TextStyle(
                            color: textoSecundario,
                            fontSize: 14,
                          ),
                        ),
                      ],
                      const SizedBox(height: 28),
                      SizedBox(
                        height: 58,
                        child: ElevatedButton(
                          onPressed: _cargando ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: verde,
                            foregroundColor: fondo,
                            disabledBackgroundColor: verde.withValues(
                              alpha: 0.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: _cargando
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: fondo,
                                  ),
                                )
                              : Text(
                                  _creandoCuenta
                                      ? 'Crear cuenta'
                                      : 'Iniciar sesión',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              _creandoCuenta
                                  ? '¿Ya tienes cuenta? '
                                  : '¿No tienes una cuenta? ',
                              style: const TextStyle(
                                color: textoSecundario,
                                fontSize: 15,
                              ),
                            ),
                            TextButton(
                              onPressed: _cargando
                                  ? null
                                  : () => setState(() {
                                      _creandoCuenta = !_creandoCuenta;
                                      _formKey.currentState?.reset();
                                    }),
                              child: Text(
                                _creandoCuenta
                                    ? 'Inicia sesión'
                                    : 'Crea una cuenta',
                                style: const TextStyle(
                                  color: verde,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shield_outlined, color: Color(0xFF8B94AA)),
                  SizedBox(width: 8),
                  Text(
                    'Tu cuenta está protegida por Firebase',
                    style: TextStyle(
                      color: Color(0xFF8B94AA),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(left: 8),
    child: Text(
      text,
      style: const TextStyle(color: textoSecundario, fontSize: 16),
    ),
  );

  Widget _inputBox({required IconData icon, required Widget child}) =>
      Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: campo,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Icon(icon, color: textoSecundario),
            const SizedBox(width: 12),
            Expanded(child: child),
          ],
        ),
      );
}
