import 'package:eagle_crm/features/auth/domain/entities/user.dart';

class AuthResponseModel {
  final User user;
  final String accessToken;
  final String refreshToken;

  AuthResponseModel({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final userData = json['user'];
    return AuthResponseModel(
      user: User(
        id: userData['id'],
        email: userData['email'],
        name: userData['name'],
        role: userData['role'] ?? 'staff',
        tenantIds: List<String>.from(userData['tenant_ids'] ?? []),
      ),
      accessToken: json['access_token'],
      refreshToken: json['refresh_token'],
    );
  }
}
