import 'package:dio/dio.dart';
import 'network_retry_status.dart';

/// Retries failed requests with exponential backoff.
class RetryInterceptor extends Interceptor {
  static const String _retryTrackingKey = 'retryTrackingEnabled';
  final Dio dio;
  final int maxRetries;

  RetryInterceptor({required this.dio, this.maxRetries = 3});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final extra = options.extra;
    int attempt = (extra['retryCount'] as int?) ?? 0;

    if (_shouldRetry(err) && attempt < maxRetries) {
      if (extra[_retryTrackingKey] != true) {
        extra[_retryTrackingKey] = true;
        NetworkRetryStatus.instance.start(options);
      }

      attempt++;
      final delay = Duration(milliseconds: 300 * (1 << attempt));
      await Future.delayed(delay);

      try {
        extra['retryCount'] = attempt;
        final response = await dio.fetch(options);
        _stopTracking(options);
        return handler.resolve(response);
      } on DioException catch (e) {
        _stopTracking(e.requestOptions);
        return handler.next(e);
      }
    }
    _stopTracking(options);
    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    final statusCode = err.response?.statusCode ?? 0;
    return err.requestOptions.method.toUpperCase() == 'GET' &&
        (err.type == DioExceptionType.connectionTimeout ||
            err.type == DioExceptionType.receiveTimeout ||
            err.type == DioExceptionType.unknown ||
            err.type == DioExceptionType.connectionError ||
            statusCode >= 500);
  }

  void _stopTracking(RequestOptions options) {
    if (options.extra.remove(_retryTrackingKey) == true) {
      NetworkRetryStatus.instance.stop(options);
    }
  }
}
