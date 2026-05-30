import 'package:dio/dio.dart';
import 'package:eagle_crm/features/packages/domain/entities/package_membership.dart';

abstract class PackageRemoteDataSource {
  Future<List<PackageMembership>> getCustomerPackages(String tenantId, String customerId);
  Future<PackageMembership> assignPackage(String tenantId, PackageMembership package);
  Future<void> decrementPackageSession(String tenantId, String packageId);
}

class PackageRemoteDataSourceImpl implements PackageRemoteDataSource {
  final Dio dio;

  PackageRemoteDataSourceImpl(this.dio);

  @override
  Future<List<PackageMembership>> getCustomerPackages(String tenantId, String customerId) async {
    final response = await dio.get('/tenants/$tenantId/customers/$customerId/packages');
    return (response.data as List).map((json) => PackageMembership(
      id: json['id'],
      customerId: customerId,
      packageName: json['package_name'],
      totalSessions: json['total_sessions'],
      remainingSessions: json['remaining_sessions'],
      expiryDate: DateTime.parse(json['expiry_date']),
    )).toList();
  }

  @override
  Future<PackageMembership> assignPackage(String tenantId, PackageMembership package) async {
    final response = await dio.post('/tenants/$tenantId/packages', data: {
      'customer_id': package.customerId,
      'package_name': package.packageName,
      'total_sessions': package.totalSessions,
      'expiry_date': package.expiryDate.toIso8601String(),
    });
    final data = response.data;
    return PackageMembership(
      id: data['id'],
      customerId: data['customer_id'],
      packageName: data['package_name'],
      totalSessions: data['total_sessions'],
      remainingSessions: data['remaining_sessions'],
      expiryDate: DateTime.parse(data['expiry_date']),
    );
  }

  @override
  Future<void> decrementPackageSession(String tenantId, String packageId) async {
    await dio.post('/tenants/$tenantId/packages/$packageId/decrement');
  }
}
