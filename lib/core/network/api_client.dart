import 'package:dio/dio.dart';

class ApiClient {
  final Dio dio;
  final String baseUrl = 'https://api.example.com/v1/';

  ApiClient(this.dio) {
    dio.options.baseUrl = baseUrl;
    dio.options.connectTimeout = const Duration(seconds: 15);
    dio.options.receiveTimeout = const Duration(seconds: 15);
    
    // Interceptors for Auth, Logging, etc. will be added later
  }
}
