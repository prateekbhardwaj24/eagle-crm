import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/network/network_info.dart';
import 'package:eagle_crm/features/services/domain/entities/service_item.dart';
import 'package:eagle_crm/features/services/domain/repositories/service_repository.dart';
import 'package:eagle_crm/features/services/data/datasources/service_remote_data_source.dart';

class ServiceRepositoryImpl implements ServiceRepository {
  final ServiceRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ServiceRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<ServiceItem>>> getServices(String tenantId) async {
    if (await networkInfo.isConnected) {
      try {
        final services = await remoteDataSource.getServices(tenantId);
        return Right(services);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, ServiceItem>> addService(String tenantId, ServiceItem service) async {
    if (await networkInfo.isConnected) {
      try {
        final newService = await remoteDataSource.addService(tenantId, service);
        return Right(newService);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, ServiceItem>> updateService(String tenantId, ServiceItem service) async {
    if (await networkInfo.isConnected) {
      try {
        final updatedService = await remoteDataSource.updateService(tenantId, service);
        return Right(updatedService);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteService(String tenantId, String serviceId) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteService(tenantId, serviceId);
        return const Right(null);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }
}


