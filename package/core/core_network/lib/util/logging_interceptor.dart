import 'package:common_util/base_log.dart';
import 'package:dio/dio.dart';

class LoggingInterceptor implements InterceptorsWrapper {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    BaseLog.debugLog(
      'LoggingInterceptor.onRequest\n'
      'baseUrl: ${options.baseUrl}\n'
      'path: ${options.path}\n'
      'data: ${options.data}\n'
      'headers: ${options.headers}',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    BaseLog.debugLog('LoggingInterceptor.onResponse.data: ${response.data}');
    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    BaseLog.debugLog('LoggingInterceptor.onError.err: ${err.message}');
    return handler.next(err);
  }
}
