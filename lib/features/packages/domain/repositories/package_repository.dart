import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/packages/domain/entities/package_membership.dart';

abstract class PackageRepository {
  Future<Either<Failure, List<PackageMembership>>> getCustomerPackages(String tenantId, String customerId);
  Future<Either<Failure, PackageMembership>> assignPackage(String tenantId, PackageMembership package);
  Future<Either<Failure, void>> decrementPackageSession(String tenantId, String packageId);
}
