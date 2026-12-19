import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class UltimaEleccionSesion {
  final String? perfilId;
  final String? cursoId;

  const UltimaEleccionSesion({this.perfilId, this.cursoId});
}

class AlmacenSesion {
  static const _claveToken = 'token_sesion';
  static const _prefijoPerfil = 'ultimo_perfil_';
  static const _prefijoCurso = 'ultimo_curso_';

  final FlutterSecureStorage _storage;

  const AlmacenSesion({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<void> guardarToken(String token) async {
    await _storage.write(key: _claveToken, value: token);
  }

  Future<String?> leerToken() async {
    return _storage.read(key: _claveToken);
  }

  Future<void> borrarToken() async {
    await _storage.delete(key: _claveToken);
  }

  String _normalizarClave(String claveUsuario) {
    return claveUsuario.trim().toLowerCase();
  }

  Future<void> guardarUltimaEleccion({
    required String claveUsuario,
    String? perfilId,
    String? cursoId,
  }) async {
    final clave = _normalizarClave(claveUsuario);
    if (clave.isEmpty) return;

    final clavePerfil = '$_prefijoPerfil$clave';
    final claveCurso = '$_prefijoCurso$clave';

    if (perfilId != null && perfilId.isNotEmpty) {
      await _storage.write(key: clavePerfil, value: perfilId);
    } else {
      await _storage.delete(key: clavePerfil);
    }

    if (cursoId != null && cursoId.isNotEmpty) {
      await _storage.write(key: claveCurso, value: cursoId);
    } else {
      await _storage.delete(key: claveCurso);
    }
  }

  Future<UltimaEleccionSesion> leerUltimaEleccion(String claveUsuario) async {
    final clave = _normalizarClave(claveUsuario);
    if (clave.isEmpty) return const UltimaEleccionSesion();

    final perfil = await _storage.read(key: '$_prefijoPerfil$clave');
    final curso = await _storage.read(key: '$_prefijoCurso$clave');
    return UltimaEleccionSesion(perfilId: perfil, cursoId: curso);
  }

  Future<void> borrarUltimaEleccion(String claveUsuario) async {
    final clave = _normalizarClave(claveUsuario);
    if (clave.isEmpty) return;

    await _storage.delete(key: '$_prefijoPerfil$clave');
    await _storage.delete(key: '$_prefijoCurso$clave');
  }

  Future<void> limpiarSesionCompleta({String? claveUsuario}) async {
    await borrarToken();
    if (claveUsuario != null && claveUsuario.trim().isNotEmpty) {
      await borrarUltimaEleccion(claveUsuario);
    }
  }
}


// import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// class AlmacenSesion {
//   static const _claveToken = 'token_sesion';
//   final FlutterSecureStorage _storage;

//   const AlmacenSesion({FlutterSecureStorage? storage})
//     : _storage = storage ?? const FlutterSecureStorage();

//   Future<void> guardarToken(String token) async {
//     await _storage.write(key: _claveToken, value: token);
//   }

//   Future<String?> leerToken() async {
//     return _storage.read(key: _claveToken);
//   }

//   Future<void> borrarToken() async {
//     await _storage.delete(key: _claveToken);
//   }
// }
