import 'package:flutter/material.dart';

import '../domain/entities/flow_cash_preferences.dart';
import '../domain/repositories/user_preferences_repository.dart';

class PreferencesSettingsScreen extends StatefulWidget {
  const PreferencesSettingsScreen({required this.repository, super.key});

  final UserPreferencesRepository repository;

  @override
  State<PreferencesSettingsScreen> createState() =>
      _PreferencesSettingsScreenState();
}

class _PreferencesSettingsScreenState extends State<PreferencesSettingsScreen> {
  static const Color fondo = Color(0xFF0D1322);
  static const Color tarjeta = Color(0xFF1A1F2F);
  static const Color secundario = Color(0xFFC0C6DD);
  static const Color verde = Color(0xFFB2F722);

  FlowCashPreferences? _preferences;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: fondo,
    appBar: AppBar(
      backgroundColor: fondo,
      title: const Text('Preferencias', style: TextStyle(color: Colors.white)),
      iconTheme: const IconThemeData(color: secundario),
    ),
    body: _preferences == null
        ? Center(
            child: _error == null
                ? const CircularProgressIndicator(color: verde)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, style: const TextStyle(color: secundario)),
                      TextButton(
                        onPressed: _load,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
          )
        : ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Notificaciones',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _preferenceTile(
                title: 'Recordatorios de deudas',
                subtitle: 'Permitir avisos relacionados con próximos pagos.',
                value: _preferences!.debtRemindersEnabled,
                onChanged: (value) =>
                    _save(_preferences!.copyWith(debtRemindersEnabled: value)),
              ),
              const SizedBox(height: 12),
              _preferenceTile(
                title: 'Resumen de actividad',
                subtitle: 'Permitir un resumen de tus movimientos.',
                value: _preferences!.activitySummaryEnabled,
                onChanged: (value) => _save(
                  _preferences!.copyWith(activitySummaryEnabled: value),
                ),
              ),
              if (_saving) ...[
                const SizedBox(height: 18),
                const Center(child: CircularProgressIndicator(color: verde)),
              ],
            ],
          ),
  );

  Widget _preferenceTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => Container(
    decoration: BoxDecoration(
      color: tarjeta,
      borderRadius: BorderRadius.circular(20),
    ),
    child: SwitchListTile(
      value: value,
      onChanged: _saving ? null : onChanged,
      activeThumbColor: verde,
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(subtitle, style: const TextStyle(color: secundario)),
    ),
  );

  Future<void> _load() async {
    if (_error != null && mounted) setState(() => _error = null);
    try {
      final value = await widget.repository.load();
      if (mounted) setState(() => _preferences = value);
    } catch (_) {
      if (mounted)
        setState(() => _error = 'No pudimos cargar tus preferencias.');
    }
  }

  Future<void> _save(FlowCashPreferences value) async {
    setState(() => _saving = true);
    try {
      await widget.repository.save(value);
      if (mounted) setState(() => _preferences = value);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar la preferencia.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
