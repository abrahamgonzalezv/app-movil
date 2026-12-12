import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/error_api.dart';
import '../../../core/storage/almacen_sesion.dart';
import '../data/auth_repositorio.dart';
import '../data/auth_repositorio_simulado.dart';
import '../domain/usuario.dart';

class IniciarSesionScreen extends StatefulWidget {
  const IniciarSesionScreen({super.key});

  @override
  State<IniciarSesionScreen> createState() => _IniciarSesionScreenState();
}

class _IniciarSesionScreenState extends State<IniciarSesionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();

  // TODO: cambiar a AuthRepositorioApi cuando la API esté lista
  final AuthRepositorio _authRepositorio = AuthRepositorioSimulado();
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

  void _navegarSegunSesion(SesionMe sesion) {
    final perfiles = sesion.perfiles;
    final cursosActivos = sesion.cursos
        .where((c) => c.estado.toLowerCase() == 'activa')
        .toList();

    final tienePerfilAlumno =
        perfiles.any((p) => p.toLowerCase() == 'alumno');
    final tienePerfilProfesor =
        perfiles.any((p) => p.toLowerCase() == 'profesor');

    if (tienePerfilAlumno && !tienePerfilProfesor && cursosActivos.isEmpty) {
      context.go('/inscripcion-no-activa');
      return;
    }

    if (perfiles.length > 1 || (tienePerfilAlumno && cursosActivos.length > 1)) {
      context.go(
        '/elegir-perfil-y-curso',
        extra: {'sesion': sesion},
      );
      return;
    }

    final perfilUnico = perfiles.isNotEmpty ? perfiles.first : 'alumno';
    final cursoUnico =
        perfilUnico.toLowerCase() == 'alumno' && cursosActivos.isNotEmpty
            ? cursosActivos.first
            : null;

    context.go(
      '/inicio-con-menu-inferior',
      extra: {
        'usuario': sesion.usuario,
        'perfil': perfilUnico,
        'curso': cursoUnico,
      },
    );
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

    try {
      final resultado = await _authRepositorio.login(
        _correoController.text.trim(),
        _contrasenaController.text,
      );

      await _almacenSesion.guardarToken(resultado.token);
      final sesion = await _authRepositorio.obtenerMe(resultado.token);

      if (!mounted) return;
      _navegarSegunSesion(sesion);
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
                        border: OutlineInputBorder(),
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
                        border: const OutlineInputBorder(),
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