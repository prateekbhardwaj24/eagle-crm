import 'package:dio/dio.dart';
import 'package:eagle_crm/features/auth/domain/entities/user.dart';

abstract class AuthRemoteDataSource {
  Future<User> login(String email, String password);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<User> login(String email, String password) async {
    final response = await dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    
    final data = response.data;
    return User(
      id: data['id'],
      email: data['email'],
      name: data['name'],
      tenantIds: List<String>.from(data['tenant_ids'] ?? []),
    );
  }

  @override
  Future<void> logout() async {
    await dio.post('/auth/logout');
  }
}
