import 'package:dio/dio.dart';
import 'package:eagle_crm/core/network/api_response.dart';

class ApiErrorParser {
  static ApiError parse(dynamic error) {
    if (error is DioException) {
      if (error.response?.data != null && error.response?.data is Map<String, dynamic>) {
        final data = error.response!.data;
        if (data['error'] != null && data['error'] is Map<String, dynamic>) {
          return ApiError.fromJson(data['error']);
        }
        return ApiError.fromJson(data);
      }
      
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiError(code: 'TIMEOUT', message: 'Connection timed out');
        case DioExceptionType.connectionError:
          return ApiError(code: 'NO_INTERNET', message: 'No internet connection');
        default:
          return ApiError(code: 'NETWORK_ERROR', message: error.message ?? 'Network error occurred');
      }
    }
    
    return ApiError(code: 'UNKNOWN', message: error.toString());
  }
}
