import 'package:flutter/material.dart';

import '../../../core/api/error_api.dart';
import '../data/auth_repositorio.dart';

class CambiarContrasenaScreen extends StatefulWidget {
  final AuthRepositorio repositorio;

  const CambiarContrasenaScreen({
    super.key,
    required this.repositorio,
  });

  @override
  State<CambiarContrasenaScreen> createState() =>
      _CambiarContrasenaScreenState();
}

class _CambiarContrasenaScreenState extends State<CambiarContrasenaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _actualCtrl = TextEditingController();
  final _nuevaCtrl = TextEditingController();
  final _confirmarCtrl = TextEditingController();

  bool _ocultarActual = true;
  bool _ocultarNueva = true;
  bool _ocultarConfirmar = true;
  bool _cargando = false;

  String? _mensajeServidor;
  bool _esExito = false;

  @override
  void dispose() {
    _actualCtrl.dispose();
    _nuevaCtrl.dispose();
    _confirmarCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    setState(() {
      _mensajeServidor = null;
      _esExito = false;
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);

    try {
      final mensaje = await widget.repositorio.cambiarContrasena(
        actual: _actualCtrl.text,
        nueva: _nuevaCtrl.text,
      );

      if (!mounted) return;
      setState(() {
        _esExito = true;
        _mensajeServidor = mensaje; // "Tu contraseña se actualizó."
      });
      _actualCtrl.clear();
      _nuevaCtrl.clear();
      _confirmarCtrl.clear();
    } on ErrorApi catch (e) {
      if (!mounted) return;
      setState(() {
        _esExito = false;
        _mensajeServidor = e.mensaje;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _esExito = false;
        _mensajeServidor = 'Ocurrió un error inesperado.';
      });
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  InputDecoration _decoracionPassword({
    required String etiqueta,
    required bool oculto,
    required VoidCallback onToggle,
  }) {
    return InputDecoration(
      labelText: etiqueta,
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        onPressed: onToggle,
        icon: Icon(oculto ? Icons.visibility : Icons.visibility_off),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cambiar contraseña')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _actualCtrl,
                obscureText: _ocultarActual,
                enabled: !_cargando,
                decoration: _decoracionPassword(
                  etiqueta: 'Contraseña actual',
                  oculto: _ocultarActual,
                  onToggle: () => setState(() => _ocultarActual = !_ocultarActual),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Ingresa tu contraseña actual.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nuevaCtrl,
                obscureText: _ocultarNueva,
                enabled: !_cargando,
                decoration: _decoracionPassword(
                  etiqueta: 'Nueva contraseña (mínimo 8 caracteres)',
                  oculto: _ocultarNueva,
                  onToggle: () => setState(() => _ocultarNueva = !_ocultarNueva),
                ),
                validator: (v) {
                  if (v == null || v.length < 8) {
                    return 'La nueva contraseña debe tener al menos 8 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmarCtrl,
                obscureText: _ocultarConfirmar,
                enabled: !_cargando,
                decoration: _decoracionPassword(
                  etiqueta: 'Confirmar nueva contraseña',
                  oculto: _ocultarConfirmar,
                  onToggle: () =>
                      setState(() => _ocultarConfirmar = !_ocultarConfirmar),
                ),
                validator: (v) {
                  if (v != _nuevaCtrl.text) {
                    return 'Las contraseñas no coinciden.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: _cargando ? null : _enviar,
                  child: _cargando
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar contraseña'),
                ),
              ),
              if (_mensajeServidor != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: _esExito
                        ? Colors.green.withValues(alpha: 0.12)
                        : Colors.red.withValues(alpha: 0.12),
                  ),
                  child: Text(
                    _mensajeServidor!,
                    style: TextStyle(
                      color: _esExito ? Colors.green.shade900 : Colors.red.shade900,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
