import 'dart:io';
import 'dart:math';
import 'package:dio/dio.dart';

/// Simulates a 30 % random network failure to test retry logic.
class FailureSimulatorInterceptor extends Interceptor {
  final Random _random = Random();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.method.toUpperCase() == 'GET' && _random.nextDouble() < 0.30) {
      if (_random.nextBool()) {
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            error: const SocketException('Simulated 30% random failure'),
          ),
        );
      }
      return handler.reject(
        DioException.badResponse(
          statusCode: 500,
          requestOptions: options,
          response: Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 500,
            data: const {'message': 'Simulated 30% random failure'},
          ),
        ),
      );
    }
    handler.next(options);
  }
}
