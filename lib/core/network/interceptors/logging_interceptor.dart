import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/config/app_config.dart';

@injectable
class LoggingInterceptor extends Interceptor {
  final Logger _logger = Logger();
  final AppConfig _config;

  LoggingInterceptor(this._config);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_config.loggingEnabled) {
      _logger.i('REQUEST[${options.method}] => PATH: ${options.path}');
      if (options.data != null) {
        _logger.d('DATA: ${options.data}');
      }
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (_config.loggingEnabled) {
      _logger.i('RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (_config.loggingEnabled) {
      _logger.e('ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}');
      _logger.e('MESSAGE: ${err.message}');
    }
    super.onError(err, handler);
  }
}
