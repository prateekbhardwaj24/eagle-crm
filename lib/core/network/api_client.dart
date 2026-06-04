import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/config/app_config.dart';

@lazySingleton
class ApiClient {
  final Dio dio;
  final AppConfig config;
  
  // Mapping for the different fake API URLs
  static const Map<String, String> endpoints = {
    'tenant': 'https://mocki.io/v1/f7ac7d8b-874e-4587-b23f-7e0fcb87e019',
    'appointments': 'https://dummyjson.com/c/12c8-25f0-4bbf-b656',
    'customers': 'https://dummyjson.com/c/cc91-b738-4bdc-bcc9',
    'staff': 'https://dummyjson.com/c/727c-d707-4a93-a3dc',
  };

  ApiClient(this.dio, this.config) {
    dio.options.baseUrl = config.baseUrl;
    dio.options.connectTimeout = const Duration(seconds: 15);
    dio.options.receiveTimeout = const Duration(seconds: 15);
    
    // Setup SSL Pinning Interceptor if enabled
    if (config.environment == AppEnvironment.prod) {
      _setupSslPinning();
    }
  }

  void _setupSslPinning() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // In real prod, verify against fingerprints
          return handler.next(options);
        },
      ),
    );
  }

  Future<Response> getEndpoint(String key) async {
    final url = endpoints[key];
    if (url == null) throw Exception("Endpoint for $key not found");
    return await dio.get(url);
  }
}
