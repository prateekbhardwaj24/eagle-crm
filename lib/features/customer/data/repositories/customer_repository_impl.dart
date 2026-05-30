import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/platform/network_info.dart';
import 'package:eagle_crm/features/sync/data/models/pending_operation_model.dart';
import 'package:eagle_crm/features/sync/domain/repositories/sync_repository.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer.dart';
import 'package:eagle_crm/features/customer/domain/repositories/customer_repository.dart';
import 'package:eagle_crm/features/customer/data/datasources/customer_remote_data_source.dart';
import 'package:eagle_crm/features/customer/data/datasources/customer_local_data_source.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerRemoteDataSource remoteDataSource;
  final CustomerLocalDataSource localDataSource;
  final SyncRepository syncRepository;
  final NetworkInfo networkInfo;

  CustomerRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.syncRepository,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Customer>>> getCustomers(String tenantId) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteCustomers = await remoteDataSource.getCustomers(tenantId);
        await localDataSource.cacheCustomers(tenantId, remoteCustomers);
        return Right(remoteCustomers);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      try {
        final localCustomers = await localDataSource.getCustomers(tenantId);
        return Right(localCustomers);
      } catch (e) {
        return Left(CacheFailure(e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, Customer>> addCustomer(String tenantId, Customer customer) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteCustomer = await remoteDataSource.addCustomer(tenantId, customer);
        await localDataSource.saveCustomer(tenantId, remoteCustomer);
        return Right(remoteCustomer);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      // Save locally first for instant UI feedback
      await localDataSource.saveCustomer(tenantId, customer, isSynced: false);
      
      // Queue the operation
      final pendingOp = PendingOperationModel()
        ..feature = 'customer'
        ..type = OperationType.create
        ..entityRemoteId = customer.id
        ..payloadJson = jsonEncode({
          'name': customer.name,
          'phone': customer.phone,
          'email': customer.email,
          'tags': customer.tags,
        })
        ..createdAt = DateTime.now()
        ..tenantId = tenantId;
      
      await syncRepository.queueOperation(pendingOp);
      
      return Right(customer);
    }
  }

  @override
  Future<Either<Failure, Customer>> updateCustomer(String tenantId, Customer customer) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteCustomer = await remoteDataSource.updateCustomer(tenantId, customer);
        await localDataSource.saveCustomer(tenantId, remoteCustomer);
        return Right(remoteCustomer);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      await localDataSource.saveCustomer(tenantId, customer, isSynced: false);
      
      final pendingOp = PendingOperationModel()
        ..feature = 'customer'
        ..type = OperationType.update
        ..entityRemoteId = customer.id
        ..payloadJson = jsonEncode({
          'name': customer.name,
          'phone': customer.phone,
          'email': customer.email,
          'tags': customer.tags,
        })
        ..createdAt = DateTime.now()
        ..tenantId = tenantId;
      
      await syncRepository.queueOperation(pendingOp);
      
      return Right(customer);
    }
  }

  @override
  Future<Either<Failure, void>> deleteCustomer(String tenantId, String customerId) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteCustomer(tenantId, customerId);
        await localDataSource.deleteCustomer(customerId);
        return const Right(null);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      await localDataSource.deleteCustomer(customerId);
      
      final pendingOp = PendingOperationModel()
        ..feature = 'customer'
        ..type = OperationType.delete
        ..entityRemoteId = customerId
        ..payloadJson = '{}'
        ..createdAt = DateTime.now()
        ..tenantId = tenantId;
      
      await syncRepository.queueOperation(pendingOp);

      return const Right(null);
    }
  }
}
