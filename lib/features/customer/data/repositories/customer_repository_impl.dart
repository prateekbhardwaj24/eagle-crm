import 'dart:convert';
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/network/network_info.dart';
import 'package:eagle_crm/core/services/image_storage_service.dart';
import 'package:eagle_crm/features/sync/data/models/pending_operation_model.dart';
import 'package:eagle_crm/features/sync/domain/repositories/sync_repository.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer_image.dart';
import 'package:eagle_crm/features/customer/domain/entities/feedback.dart';
import 'package:eagle_crm/features/customer/domain/repositories/customer_repository.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/booking/domain/repositories/booking_repository.dart';
import 'package:eagle_crm/features/customer/data/datasources/customer_remote_data_source.dart';
import 'package:eagle_crm/features/customer/data/datasources/customer_local_data_source.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: CustomerRepository)
class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerRemoteDataSource remoteDataSource;
  final CustomerLocalDataSource localDataSource;
  final SyncRepository syncRepository;
  final BookingRepository bookingRepository;
  final ImageStorageService imageStorageService;
  final NetworkInfo networkInfo;

  CustomerRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.syncRepository,
    required this.bookingRepository,
    required this.imageStorageService,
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
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      try {
        final localCustomers = await localDataSource.getCustomers(tenantId);
        return Right(localCustomers);
      } catch (e) {
        return Left(CacheFailure(message: e.toString()));
      }
    }
  }

  @override
  Future<Either<Failure, Customer>> getCustomerDetails(String tenantId, String customerId) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteCustomer = await remoteDataSource.getCustomerDetails(tenantId, customerId);
        await localDataSource.saveCustomer(tenantId, remoteCustomer);
        return Right(remoteCustomer);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, List<Booking>>> getCustomerHistory(String tenantId, String customerId) async {
    return await bookingRepository.getCustomerBookings(tenantId, customerId);
  }

  @override
  Future<Either<Failure, Customer>> addCustomer(String tenantId, Customer customer) async {
    if (await networkInfo.isConnected) {
      try {
        final remoteCustomer = await remoteDataSource.addCustomer(tenantId, customer);
        await localDataSource.saveCustomer(tenantId, remoteCustomer);
        return Right(remoteCustomer);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      await localDataSource.saveCustomer(tenantId, customer, isSynced: false);
      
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
        return Left(ServerFailure(message: e.toString()));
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
        return Left(ServerFailure(message: e.toString()));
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

  @override
  Future<Either<Failure, List<CustomerImage>>> getCustomerImages(String tenantId, String customerId) async {
    if (await networkInfo.isConnected) {
      try {
        final images = await remoteDataSource.getCustomerImages(tenantId, customerId);
        return Right(images);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, CustomerImage>> uploadCustomerImage({
    required String tenantId,
    required String customerId,
    required File imageFile,
    required ImageType type,
    String? bookingId,
    String? notes,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final url = await imageStorageService.uploadImage(
          file: imageFile,
          path: 'tenants/$tenantId/customers/$customerId/${type.name}',
          metadata: {
            'tenantId': tenantId,
            'customerId': customerId,
            'type': type.name,
            if (bookingId != null) 'bookingId': bookingId,
          },
        );

        final customerImage = CustomerImage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          url: url,
          type: type,
          createdAt: DateTime.now(),
          bookingId: bookingId,
          notes: notes,
        );

        final savedImage = await remoteDataSource.saveImageMetadata(tenantId, customerId, customerImage);
        return Right(savedImage);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, List<CustomerFeedback>>> getCustomerFeedback(String tenantId, String customerId) async {
    if (await networkInfo.isConnected) {
      try {
        final feedback = await remoteDataSource.getCustomerFeedback(tenantId, customerId);
        return Right(feedback);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, CustomerFeedback>> submitFeedback(String tenantId, CustomerFeedback feedback) async {
    if (await networkInfo.isConnected) {
      try {
        final savedFeedback = await remoteDataSource.submitFeedback(tenantId, feedback);
        return Right(savedFeedback);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }
}
