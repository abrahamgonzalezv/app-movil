import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servidores/core/storage/almacen_sesion.dart';
import 'package:servidores/features/auth/application/sesion_provider.dart';
import 'package:servidores/features/auth/domain/curso.dart';
import 'package:servidores/features/auth/domain/usuario.dart';

class _AlmacenSesionFake extends AlmacenSesion {
  final Map<String, UltimaEleccionSesion> _guardado = {};

  @override
  Future<UltimaEleccionSesion> leerUltimaEleccion(String claveUsuario) async {
    return _guardado[claveUsuario] ??
        const UltimaEleccionSesion(perfilId: null, cursoId: null);
  }

  @override
  Future<void> guardarUltimaEleccion({
    required String claveUsuario,
    String? perfilId,
    String? cursoId,
  }) async {
    _guardado[claveUsuario] = UltimaEleccionSesion(
      perfilId: perfilId,
      cursoId: cursoId,
    );
  }
}

void main() {
  group('SesionNotifier / sesionProvider', () {
    late _AlmacenSesionFake almacenFake;
    late ProviderContainer container;

    setUp(() {
      almacenFake = _AlmacenSesionFake();
      container = ProviderContainer(
        overrides: [
          almacenSesionProvider.overrideWithValue(almacenFake),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('hidratarDesdeSesionMe recuerda perfil y curso guardados', () async {
      final curso1 = Curso(id: 101, nombre: 'Curso 1', estado: 'activa');
      final curso2 = Curso(id: 102, nombre: 'Curso 2', estado: 'activa');
      final usuario = Usuario(
        id: 2,
        nombre: 'Varios Cursos Prueba',
        correo: 'varios@prueba.app',
      );

      await almacenFake.guardarUltimaEleccion(
        claveUsuario: 'varios@prueba.app',
        perfilId: 'alumno',
        cursoId: '102',
      );

      final sesionMe = SesionMe(
        usuario: usuario,
        perfiles: ['alumno'],
        cursos: [curso1, curso2],
      );

      await container
          .read(sesionProvider.notifier)
          .hidratarDesdeSesionMe(sesionMe);

      final estado = container.read(sesionProvider);
      expect(estado.tieneSesion, isTrue);
      expect(estado.usuario?.correo, 'varios@prueba.app');
      expect(estado.perfilActivo, 'alumno');
      expect(estado.cursoActivo?.id, 102);
      expect(estado.cargando, isFalse);
    });

    test(
      'confirmarSeleccion persiste perfil y curso y cambiarPerfil limpia curso si no es alumno',
      () async {
        final curso1 = Curso(id: 101, nombre: 'Curso 1', estado: 'activa');
        final usuario = Usuario(
          id: 4,
          nombre: 'Ambos Perfiles Prueba',
          correo: 'ambos@prueba.app',
        );

        final notifier = container.read(sesionProvider.notifier);
        await notifier.hidratarDesdeSesionMe(
          SesionMe(
            usuario: usuario,
            perfiles: ['alumno', 'profesor'],
            cursos: [curso1],
          ),
        );

        await notifier.confirmarSeleccion(perfil: 'alumno', curso: curso1);
        expect(container.read(sesionProvider).perfilActivo, 'alumno');
        expect(container.read(sesionProvider).cursoActivo?.id, 101);

        final guardado = almacenFake._guardado['ambos@prueba.app'];
        expect(guardado?.perfilId, 'alumno');
        expect(guardado?.cursoId, '101');

        await notifier.cambiarPerfil('profesor');
        final estadoProfesor = container.read(sesionProvider);
        expect(estadoProfesor.perfilActivo, 'profesor');
        expect(estadoProfesor.cursoActivo, isNull);
      },
    );

    test('limpiar restablece el estado de sesión', () async {
      final usuario = Usuario(
        id: 1,
        nombre: 'Alumno Prueba',
        correo: 'alumno@prueba.app',
      );
      final notifier = container.read(sesionProvider.notifier);

      await notifier.hidratarDesdeSesionMe(
        SesionMe(
          usuario: usuario,
          perfiles: ['alumno'],
          cursos: [Curso(id: 101, nombre: 'Curso 1', estado: 'activa')],
        ),
      );

      notifier.limpiar();

      final estado = container.read(sesionProvider);
      expect(estado.tieneSesion, isFalse);
      expect(estado.usuario, isNull);
      expect(estado.perfilActivo, isNull);
      expect(estado.cursoActivo, isNull);
    });
  });
}
