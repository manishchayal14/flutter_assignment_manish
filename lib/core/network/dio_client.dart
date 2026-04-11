import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import 'failure_simulator_interceptor.dart';
import 'retry_interceptor.dart';

/// Factory that produces configured [Dio] instances.
class DioClient {
  DioClient._();

  /// Dio for ReqRes API.
  static Dio reqRes() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.reqResBaseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          if (ApiConstants.hasReqResApiKey)
            'x-api-key': ApiConstants.reqResApiKey,
        },
      ),
    );
    _addInterceptors(dio);
    return dio;
  }

  /// Dio for TMDB API.
  static Dio tmdb() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.tmdbBaseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        queryParameters: {'api_key': ApiConstants.tmdbApiKey},
        headers: {'Content-Type': 'application/json'},
      ),
    );
    _addInterceptors(dio);
    return dio;
  }

  static void _addInterceptors(Dio dio) {
    // Order matters: failure simulator first, then retry wraps around it.
    dio.interceptors.addAll([
      FailureSimulatorInterceptor(),
      RetryInterceptor(dio: dio),
      LogInterceptor(requestBody: true, responseBody: true),
    ]);
  }
}
