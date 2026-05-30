import 'package:dio/dio.dart';
import 'package:eagle_crm/features/services/domain/entities/service_item.dart';

abstract class ServiceRemoteDataSource {
  Future<List<ServiceItem>> getServices(String tenantId);
  Future<ServiceItem> addService(String tenantId, ServiceItem service);
  Future<ServiceItem> updateService(String tenantId, ServiceItem service);
  Future<void> deleteService(String tenantId, String serviceId);
}

class ServiceRemoteDataSourceImpl implements ServiceRemoteDataSource {
  final Dio dio;

  ServiceRemoteDataSourceImpl(this.dio);

  @override
  Future<List<ServiceItem>> getServices(String tenantId) async {
    final response = await dio.get('/tenants/$tenantId/services');
    return (response.data as List).map((json) => ServiceItem(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      durationMinutes: json['duration_minutes'],
      basePrice: (json['base_price'] as num).toDouble(),
      description: json['description'],
    )).toList();
  }

  @override
  Future<ServiceItem> addService(String tenantId, ServiceItem service) async {
    final response = await dio.post('/tenants/$tenantId/services', data: {
      'name': service.name,
      'category': service.category,
      'duration_minutes': service.durationMinutes,
      'base_price': service.basePrice,
      'description': service.description,
    });
    final data = response.data;
    return ServiceItem(
      id: data['id'],
      name: data['name'],
      category: data['category'],
      durationMinutes: data['duration_minutes'],
      basePrice: (data['base_price'] as num).toDouble(),
      description: data['description'],
    );
  }

  @override
  Future<ServiceItem> updateService(String tenantId, ServiceItem service) async {
    final response = await dio.patch('/tenants/$tenantId/services/${service.id}', data: {
      'name': service.name,
      'category': service.category,
      'duration_minutes': service.durationMinutes,
      'base_price': service.basePrice,
      'description': service.description,
    });
    final data = response.data;
    return ServiceItem(
      id: data['id'],
      name: data['name'],
      category: data['category'],
      durationMinutes: data['duration_minutes'],
      basePrice: (data['base_price'] as num).toDouble(),
      description: data['description'],
    );
  }

  @override
  Future<void> deleteService(String tenantId, String serviceId) async {
    await dio.delete('/tenants/$tenantId/services/$serviceId');
  }
}
