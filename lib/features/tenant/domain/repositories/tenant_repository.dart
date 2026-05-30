import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import '../entities/tenant.dart';

abstract class TenantRepository {
  Future<Either<Failure, List<Tenant>>> getTenants();
  Future<Either<Failure, Tenant>> getTenantDetails(String tenantId);
  Future<Either<Failure, void>> saveSelectedTenant(Tenant tenant);
  Future<Either<Failure, Tenant?>> getSelectedTenant();
}
