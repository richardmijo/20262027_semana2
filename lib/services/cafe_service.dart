import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:semana2/data/cafes_respaldo.dart';
import 'package:semana2/models/cafe_model.dart';

class CafeService {
  late final Dio _dio;

  /// true cuando la última carga usó los datos de respaldo porque
  /// el servidor respondió con error (por ejemplo 502).
  bool usandoRespaldo = false;

  static const String _baseUrl = 'https://api.sampleapis.com';
  static const String _coffeEndpoint = '/coffee/hot';

  CafeService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: Duration(seconds: 8),
        receiveTimeout: Duration(seconds: 8),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          log('Dio request');
          return handler.next(options);
        },
        onResponse: (options, handler) {
          log('Dio response');
          return handler.next(options);
        },
        onError: (options, handler) {
          log('Dio error');
          return handler.next(options);
        },
      ),
    );
  }

  /// Libera el cliente HTTP. Lo llama el State dueño del servicio en dispose.
  void cerrar() => _dio.close();

  Future<List<CafeModel>> obtenerCafes() async {
    try {
      final reponse = await _dio.get(_coffeEndpoint);
      if (reponse.statusCode == 200) {
        usandoRespaldo = false;
        final List<dynamic> data = reponse.data as List<dynamic>;
        return data.map((item) => CafeModel.fromJson(item)).toList();
      } else {
        throw Exception(
          'El servidor respondio con codifo ${reponse.statusCode}',
        );
      }
    } on DioException catch (dioError) {
      // El servidor está caído (5xx): mostramos los datos de respaldo.
      // Si NO hay internet (modo avión) esto no aplica y sale el error.
      final codigo = dioError.response?.statusCode ?? 0;
      if (dioError.type == DioExceptionType.badResponse && codigo >= 500) {
        usandoRespaldo = true;
        return cafesRespaldo.map(CafeModel.fromJson).toList();
      }
      throw Exception(interpretarDioError(dioError));
    } catch (e) {
      throw Exception('Ocurrio un error inesperado al procesar los datos');
    }
  }

  /// Traduce el error de Dio a un mensaje entendible para el usuario.
  String interpretarDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'El servidor tardó demasiado en responder.';
      case DioExceptionType.connectionError:
        return 'No hay conexión a internet. Revisa el modo avión o tu Wi-Fi.';
      case DioExceptionType.badResponse:
        return 'El servidor respondió con un error (${error.response?.statusCode}).';
      case DioExceptionType.cancel:
        return 'La petición fue cancelada.';
      default:
        return 'Error de red. Intenta de nuevo.';
    }
  }
}
