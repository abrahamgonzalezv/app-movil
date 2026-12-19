import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/error_api.dart';
import '../../../core/providers/repositorios_provider.dart';
import '../../../core/storage/almacen_sesion.dart';
import '../application/sesion_provider.dart';
import '../domain/usuario.dart';

class IniciarSesionScreen extends ConsumerStatefulWidget {
  const IniciarSesionScreen({super.key});

  @override
  ConsumerState<IniciarSesionScreen> createState() => _IniciarSesionScreenState();
}

class _IniciarSesionScreenState extends ConsumerState<IniciarSesionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();

  final AlmacenSesion _almacenSesion = const AlmacenSesion();

  bool _ocultarContrasena = true;
  bool _cargando = false;
  String? _mensajeError;

  @override
  void dispose() {
    _correoController.dispose();
    _contrasenaController.dispose();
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

  String? _validarContrasena(String? valor) {
    final texto = valor ?? '';
    if (texto.isEmpty) {
      return 'Ingresa tu contraseña.';
    }
    return null;
  }

  Future<void> _navegarSegunSesion(SesionMe sesion) async {
    final notifier = ref.read(sesionProvider.notifier);
    await notifier.hidratarDesdeSesionMe(sesion);
    if (!mounted) return;

    final estado = ref.read(sesionProvider);
    final perfiles = estado.perfiles;
    final cursosActivos = estado.cursosActivos;

    final tienePerfilAlumno = perfiles.any((p) => p.toLowerCase() == 'alumno');
    final tienePerfilProfesor = perfiles.any(
      (p) => p.toLowerCase() == 'profesor',
    );

    if (tienePerfilAlumno && !tienePerfilProfesor && cursosActivos.isEmpty) {
      context.go('/inscripcion-no-activa');
      return;
    }

    final yaTieneEleccionValida =
        estado.perfilActivo != null &&
        (estado.perfilActivo!.toLowerCase() != 'alumno' ||
            estado.cursoActivo != null);

    if (yaTieneEleccionValida) {
      context.go('/inicio-con-menu-inferior');
      return;
    }

    if (perfiles.length > 1 ||
        (tienePerfilAlumno && cursosActivos.length > 1)) {
      context.go('/elegir-perfil-y-curso');
      return;
    }

    final perfilUnico = perfiles.isNotEmpty ? perfiles.first : 'alumno';
    final cursoUnico =
        perfilUnico.toLowerCase() == 'alumno' && cursosActivos.isNotEmpty
            ? cursosActivos.first
            : null;

    await notifier.confirmarSeleccion(perfil: perfilUnico, curso: cursoUnico);
    if (!mounted) return;
    context.go('/inicio-con-menu-inferior');
  }

  Future<void> _enviarFormulario() async {
    setState(() {
      _mensajeError = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _cargando = true;
    });

    final authRepositorio = ref.read(authRepositorioProvider);

    try {
      final resultado = await authRepositorio.login(
        _correoController.text.trim(),
        _contrasenaController.text,
      );

      await _almacenSesion.guardarToken(resultado.token);
      final sesion = await authRepositorio.obtenerMe(resultado.token);

      if (!mounted) return;
      await _navegarSegunSesion(sesion);
    } on ErrorApi catch (e) {
      if (!mounted) return;
      setState(() {
        _mensajeError = e.mensaje;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _mensajeError = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _cargando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Iniciar sesión'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _cargando ? null : () => context.go('/bienvenida'),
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
                    TextFormField(
                      controller: _correoController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      enabled: !_cargando,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: _validarCorreo,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _contrasenaController,
                      obscureText: _ocultarContrasena,
                      textInputAction: TextInputAction.done,
                      enabled: !_cargando,
                      onFieldSubmitted: (_) =>
                          _cargando ? null : _enviarFormulario(),
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _ocultarContrasena
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: _cargando
                              ? null
                              : () {
                                  setState(() {
                                    _ocultarContrasena = !_ocultarContrasena;
                                  });
                                },
                        ),
                      ),
                      validator: _validarContrasena,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _cargando
                            ? null
                            : () => context.go('/recuperar-contrasena'),
                        child: const Text('¿Olvidaste tu contraseña?'),
                      ),
                    ),
                    if (_mensajeError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _mensajeError!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: _cargando ? null : _enviarFormulario,
                        child: _cargando
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text('Iniciar sesión'),
                      ),
                    ),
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
