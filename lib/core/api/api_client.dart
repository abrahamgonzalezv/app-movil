import 'package:dio/dio.dart';
import '../config/entorno.dart';

class ClienteApi {
  final Dio dio;

  ClienteApi({Dio? dioCliente})
      : dio = dioCliente ??
            Dio(
              BaseOptions(
                baseUrl: Entorno.baseUrl,
                connectTimeout: const Duration(seconds: 20),
                receiveTimeout: const Duration(seconds: 20),
              ),
            );
}