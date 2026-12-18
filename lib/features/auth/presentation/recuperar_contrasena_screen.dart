import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/repositorios_provider.dart';

class RecuperarContrasenaScreen extends ConsumerStatefulWidget {
  const RecuperarContrasenaScreen({super.key});

  @override
  ConsumerState<RecuperarContrasenaScreen> createState() =>
      _RecuperarContrasenaScreenState();
}

class _RecuperarContrasenaScreenState
    extends ConsumerState<RecuperarContrasenaScreen> {
  static const String _mensajeConfirmacionDefecto =
      'Si el correo está registrado, te enviamos un enlace para cambiar tu contraseña.';

  final _formKey = GlobalKey<FormState>();
  final _correoController = TextEditingController();

  bool _enviando = false;
  String? _mensajeConfirmacion;

  @override
  void dispose() {
    _correoController.dispose();
    super.dispose();
  }

  String? _validarCorreo(String? valor) {
    final texto = (valor ?? '').trim();
    if (texto.isEmpty) {
      return 'Ingresa tu correo electrónico.';
    }
    final correoValido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(texto);
    if (!correoValido) {
      return 'Ingresa un correo electrónico válido.';
    }
    return null;
  }

  Future<void> _enviarSolicitud() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _enviando = true;
      _mensajeConfirmacion = null;
    });

    final authRepositorio = ref.read(authRepositorioProvider);
    String mensaje = _mensajeConfirmacionDefecto;
    try {
      mensaje = await authRepositorio.recuperarContrasena(
        _correoController.text.trim(),
      );
    } catch (_) {
      mensaje = _mensajeConfirmacionDefecto;
    } finally {
      if (mounted) {
        setState(() {
          _enviando = false;
          _mensajeConfirmacion = mensaje.isNotEmpty
              ? mensaje
              : _mensajeConfirmacionDefecto;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recuperar contraseña'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _enviando ? null : () => context.go('/iniciar-sesion'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Ingresa tu correo y te indicaremos los pasos para recuperar tu acceso.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _correoController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      enabled: !_enviando,
                      onFieldSubmitted: (_) =>
                          _enviando ? null : _enviarSolicitud(),
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: _validarCorreo,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: _enviando ? null : _enviarSolicitud,
                        child: _enviando
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text('Enviar enlace'),
                      ),
                    ),
                    if (_mensajeConfirmacion != null) ...[
                      const SizedBox(height: 20),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            _mensajeConfirmacion!,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}