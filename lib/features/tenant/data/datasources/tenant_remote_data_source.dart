import 'package:dio/dio.dart';
import 'package:eagle_crm/features/tenant/data/models/tenant_model.dart';
import 'package:injectable/injectable.dart';

abstract class TenantRemoteDataSource {
  Future<List<TenantModel>> getTenants();
  Future<TenantModel> getTenantDetails(String tenantId);
  Future<TenantModel> getTenantSettings(String tenantId);
}

@LazySingleton(as: TenantRemoteDataSource)
class TenantRemoteDataSourceImpl implements TenantRemoteDataSource {
  final Dio dio;
  static const String tenantUrl = 'https://mocki.io/v1/f7ac7d8b-874e-4587-b23f-7e0fcb87e019';

  TenantRemoteDataSourceImpl(this.dio);

  @override
  Future<List<TenantModel>> getTenants() async {
    final tenant = await getTenantSettings('');
    return [tenant];
  }

  @override
  Future<TenantModel> getTenantDetails(String tenantId) async {
    return await getTenantSettings(tenantId);
  }

  @override
  Future<TenantModel> getTenantSettings(String tenantId) async {
    final response = await dio.get(tenantUrl);
    final data = response.data;
    
    final settingsData = data['settings'] ?? {};
    
    return TenantModel()
      ..remoteId = data['id'] ?? tenantId
      ..name = data['name'] ?? 'Unknown Tenant'
      ..logoUrl = data['logo_url'] ?? ''
      ..settings = (TenantSettingsModel()
        ..primaryColor = settingsData['primary_color'] ?? '#6200EE'
        ..secondaryColor = settingsData['secondary_color'] ?? '#9C27B0'
        ..currency = settingsData['currency'] ?? 'INR'
        ..timezone = settingsData['timezone'] ?? 'UTC'
        ..enableProductRecommendations = settingsData['enable_product_recommendations'] ?? false
        ..enableAttendance = settingsData['enable_attendance'] ?? false);
  }
}
