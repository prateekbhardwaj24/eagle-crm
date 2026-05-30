import 'package:dio/dio.dart';
import 'package:eagle_crm/features/tenant/domain/entities/tenant.dart';
import 'package:eagle_crm/features/tenant/domain/entities/tenant_settings.dart';

abstract class TenantRemoteDataSource {
  Future<List<Tenant>> getTenants();
  Future<Tenant> getTenantDetails(String tenantId);
}

class TenantRemoteDataSourceImpl implements TenantRemoteDataSource {
  final Dio dio;

  TenantRemoteDataSourceImpl(this.dio);

  @override
  Future<List<Tenant>> getTenants() async {
    final response = await dio.get('/tenants');
    return (response.data as List).map((json) => _mapJsonToTenant(json)).toList();
  }

  @override
  Future<Tenant> getTenantDetails(String tenantId) async {
    final response = await dio.get('/tenants/$tenantId');
    return _mapJsonToTenant(response.data);
  }

  Tenant _mapJsonToTenant(Map<String, dynamic> json) {
    return Tenant(
      id: json['id'],
      name: json['name'],
      logoUrl: json['logo_url'],
      settings: TenantSettings(
        primaryColor: json['settings']['primary_color'] ?? '#2196F3',
        enableProductRecommendations: json['settings']['enable_product_recommendations'] ?? false,
        enableAttendance: json['settings']['enable_attendance'] ?? false,
      ),
    );
  }
}
