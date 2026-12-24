import 'package:flutter_test/flutter_test.dart';
import 'package:servidores/core/api/error_api.dart';
import 'package:servidores/features/auth/data/auth_repositorio_simulado.dart';

void main() {
  group('AuthRepositorioSimulado', () {
    late AuthRepositorioSimulado repo;

    setUp(() {
      repo = AuthRepositorioSimulado();
    });

    test('1. login correcto devuelve token y usuario', () async {
      final res = await repo.login('alumno@prueba.app', 'Prueba123');
      expect(res.token, 'token_simulado_alumno');
      expect(res.usuario.correo, 'alumno@prueba.app');
    });

    test('2. credenciales inválidas lanza credenciales_invalidas', () async {
      expect(
        () => repo.login('profesor@prueba.app', 'MalPassword'),
        throwsA(
          isA<ErrorApi>().having(
            (e) => e.codigo,
            'codigo',
            'credenciales_invalidas',
          ),
        ),
      );
    });

    test('3. bloqueo al 5.º intento fallido lanza cuenta bloqueada (429)', () async {
      // Usamos un correo distinto para no bloquear a alumno@prueba.app
      const correoBloqueo = 'baja@prueba.app';

      for (var i = 0; i < 4; i++) {
        try {
          await repo.login(correoBloqueo, 'Incorrecta');
        } catch (_) {}
      }

      expect(
        () => repo.login(correoBloqueo, 'Incorrecta'),
        throwsA(
          isA<ErrorApi>().having(
            (e) => e.codigo,
            'codigo',
            'cuenta_bloqueada',
          ),
        ),
      );
    });

    test('4. obtenerMe funciona con los 5 usuarios simulados', () async {
      final casos = {
        'token_simulado_alumno': 'alumno@prueba.app',
        'token_simulado_varios': 'varios@prueba.app',
        'token_simulado_profesor': 'profesor@prueba.app',
        'token_simulado_ambos': 'ambos@prueba.app',
        'token_simulado_baja': 'baja@prueba.app',
      };

      for (final entry in casos.entries) {
        final sesion = await repo.obtenerMe(entry.key);
        expect(sesion.usuario.correo, entry.value);
      }
    });

    test('5. token desconocido responde sesion_invalida', () async {
      expect(
        () => repo.obtenerMe('token_inexistente_999'),
        throwsA(
          isA<ErrorApi>().having(
            (e) => e.codigo,
            'codigo',
            'sesion_invalida',
          ),
        ),
      );
    });

    test('6. token vacío responde sesion_invalida', () async {
      expect(
        () => repo.obtenerMe('   '),
        throwsA(
          isA<ErrorApi>().having(
            (e) => e.codigo,
            'codigo',
            'sesion_invalida',
          ),
        ),
      );
    });
  });
}
