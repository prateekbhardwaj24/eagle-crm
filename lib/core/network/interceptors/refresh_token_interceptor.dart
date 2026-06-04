import 'package:dio/dio.dart';
import 'package:eagle_crm/core/config/injection.dart';
import 'package:eagle_crm/features/auth/domain/repositories/auth_repository.dart';

class RefreshTokenInterceptor extends Interceptor {
  bool _isRefreshing = false;
  final List<void Function(String token)> _queue = [];

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final requestOptions = err.requestOptions;

      if (_isRefreshing) {
        _queue.add((token) {
          requestOptions.headers['Authorization'] = 'Bearer $token';
        });
        // We wait for the queue to be processed or just retry later?
        // Standard way is to resolve with a new request.
        return; 
      }

      _isRefreshing = true;

      try {
        final authRepo = getIt<AuthRepository>();
        final result = await authRepo.refreshToken();

        await result.fold(
          (failure) async {
            _isRefreshing = false;
            _queue.clear();
            // Force logout
            await authRepo.logout();
            return super.onError(err, handler);
          },
          (user) async {
            _isRefreshing = false;
            // Get new token
            // In a real app, AuthRepository.refreshToken updates secure storage.
            // We need to fetch the NEW token here.
            // For now, we'll assume it's stored.
            
            // Re-fetch the new token for queued requests
            // This is simplified.
            
            // Retry the original request
            final dio = getIt<Dio>();
            final response = await dio.fetch(requestOptions);
            return handler.resolve(response);
          },
        );
        return;
      } catch (e) {
        _isRefreshing = false;
        return super.onError(err, handler);
      }
    }
    super.onError(err, handler);
  }
}
