import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/network/network_info.dart';
import 'package:eagle_crm/features/packages/domain/entities/package_membership.dart';
import 'package:eagle_crm/features/packages/domain/repositories/package_repository.dart';
import 'package:eagle_crm/features/packages/data/datasources/package_remote_data_source.dart';

class PackageRepositoryImpl implements PackageRepository {
  final PackageRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  PackageRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<PackageMembership>>> getCustomerPackages(String tenantId, String customerId) async {
    if (await networkInfo.isConnected) {
      try {
        final packages = await remoteDataSource.getCustomerPackages(tenantId, customerId);
        return Right(packages);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, PackageMembership>> assignPackage(String tenantId, PackageMembership package) async {
    if (await networkInfo.isConnected) {
      try {
        final newPackage = await remoteDataSource.assignPackage(tenantId, package);
        return Right(newPackage);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> decrementPackageSession(String tenantId, String packageId) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.decrementPackageSession(tenantId, packageId);
        return const Right(null);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }
}


