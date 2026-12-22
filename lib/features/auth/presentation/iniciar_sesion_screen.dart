import 'dart:async';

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
  bool _mostrarReintentarSinRed = false;
  String? _mensajeError;
  ErrorApi? _ultimoErrorBloqueo;
  int _segundosBloqueoRestantes = 0;
  Timer? _timerBloqueo;

  @override
  void dispose() {
    _timerBloqueo?.cancel();
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  void _iniciarContadorBloqueo(ErrorApi error) {
    _timerBloqueo?.cancel();

    final segundosIniciales = error.reintentarEnSegundos ?? 900;
    if (segundosIniciales <= 0) {
      setState(() {
        _ultimoErrorBloqueo = null;
        _segundosBloqueoRestantes = 0;
        _mensajeError = null;
      });
      return;
    }

    setState(() {
      _ultimoErrorBloqueo = error;
      _segundosBloqueoRestantes = segundosIniciales;
      _mostrarReintentarSinRed = false;
      _mensajeError = error.mensaje;
    });

    _timerBloqueo = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_segundosBloqueoRestantes <= 1) {
        timer.cancel();
        setState(() {
          _segundosBloqueoRestantes = 0;
          _ultimoErrorBloqueo = null;
          _mensajeError = null;
        });
      } else {
        setState(() {
          _segundosBloqueoRestantes -= 1;
        });
      }
    });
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
    if (_segundosBloqueoRestantes > 0) return;

    setState(() {
      _mensajeError = null;
      _mostrarReintentarSinRed = false;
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
      _timerBloqueo?.cancel();
      _ultimoErrorBloqueo = null;
      _segundosBloqueoRestantes = 0;
      await _navegarSegunSesion(sesion);
    } on ErrorSinRed catch (e) {
      if (!mounted) return;
      setState(() {
        _mensajeError = e.mensaje;
        _mostrarReintentarSinRed = true;
      });
    } on ErrorApi catch (e) {
      if (!mounted) return;
      if (e.esCuentaBloqueada) {
        _iniciarContadorBloqueo(e);
      } else {
        setState(() {
          _mensajeError = e.mensaje;
          _mostrarReintentarSinRed = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _mensajeError = e.toString();
        _mostrarReintentarSinRed = false;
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
    final bloqueado = _segundosBloqueoRestantes > 0;
    final textoReintento = bloqueado
        ? (_ultimoErrorBloqueo?.textoReintentoMinutos(
              _segundosBloqueoRestantes,
            ) ??
            'Intenta de nuevo en ${(_segundosBloqueoRestantes / 60).ceil()} min')
        : null;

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
                      enabled: !_cargando && !bloqueado,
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
                      enabled: !_cargando && !bloqueado,
                      onFieldSubmitted: (_) =>
                          (_cargando || bloqueado) ? null : _enviarFormulario(),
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
                    if (textoReintento != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        textoReintento,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (_mostrarReintentarSinRed && !_cargando) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: bloqueado ? null : _enviarFormulario,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed:
                            (_cargando || bloqueado) ? null : _enviarFormulario,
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
