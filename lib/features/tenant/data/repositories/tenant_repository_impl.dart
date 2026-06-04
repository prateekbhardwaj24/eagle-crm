import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/network/network_info.dart';
import 'package:eagle_crm/features/tenant/domain/entities/tenant.dart';
import 'package:eagle_crm/features/tenant/domain/repositories/tenant_repository.dart';
import 'package:eagle_crm/features/tenant/data/datasources/tenant_remote_data_source.dart';
import 'package:eagle_crm/features/tenant/data/datasources/tenant_local_data_source.dart';
import 'package:eagle_crm/features/tenant/data/models/tenant_model.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: TenantRepository)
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
        final tenantModels = await remoteDataSource.getTenants();
        final tenants = tenantModels.map((m) => m.toEntity()).toList();
        await localDataSource.saveTenants(tenantModels);
        return Right(tenants);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      try {
        final localTenantModels = await localDataSource.getTenants();
        final tenants = localTenantModels.map((m) => m.toEntity()).toList();
        return Right(tenants);
      } catch (e) {
        return Left(CacheFailure(message: e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, Tenant>> getTenantDetails(String tenantId) async {
    if (await networkInfo.isConnected) {
      try {
        final tenantModel = await remoteDataSource.getTenantDetails(tenantId);
        return Right(tenantModel.toEntity());
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> saveSelectedTenant(Tenant tenant) async {
    try {
      final tenantModel = TenantModel.fromEntity(tenant);
      await localDataSource.saveSelectedTenant(tenantModel);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Tenant?>> getSelectedTenant() async {
    try {
      final tenantModel = await localDataSource.getSelectedTenant();
      return Right(tenantModel?.toEntity());
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }
}


