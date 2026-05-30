import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/platform/network_info.dart';
import 'package:eagle_crm/features/tenant/domain/entities/tenant.dart';
import 'package:eagle_crm/features/tenant/domain/repositories/tenant_repository.dart';
import 'package:eagle_crm/features/tenant/data/datasources/tenant_remote_data_source.dart';
import 'package:eagle_crm/features/tenant/data/datasources/tenant_local_data_source.dart';

class TenantRepositoryImpl implements TenantRepository {
  final TenantRemoteDataSource remoteDataSource;
  final TenantLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  TenantRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Tenant>>> getTenants() async {
    if (await networkInfo.isConnected) {
      try {
        final tenants = await remoteDataSource.getTenants();
        await localDataSource.saveTenants(tenants);
        return Right(tenants);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      final localTenants = await localDataSource.getTenants();
      return Right(localTenants);
    }
  }

  @override
  Future<Either<Failure, Tenant>> getTenantDetails(String tenantId) async {
    if (await networkInfo.isConnected) {
      try {
        final tenant = await remoteDataSource.getTenantDetails(tenantId);
        return Right(tenant);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> saveSelectedTenant(Tenant tenant) async {
    try {
      await localDataSource.saveSelectedTenant(tenant);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Tenant?>> getSelectedTenant() async {
    try {
      final tenant = await localDataSource.getSelectedTenant();
      return Right(tenant);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
