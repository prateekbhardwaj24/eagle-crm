import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/network/network_info.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/booking/domain/repositories/booking_repository.dart';
import 'package:eagle_crm/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:eagle_crm/features/booking/data/datasources/booking_local_data_source.dart';
import 'package:eagle_crm/features/sync/domain/repositories/sync_repository.dart';
import 'package:eagle_crm/features/sync/data/models/pending_operation_model.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: BookingRepository)
class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource remoteDataSource;
  final BookingLocalDataSource localDataSource;
  final SyncRepository syncRepository;
  final NetworkInfo networkInfo;

  BookingRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.syncRepository,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Booking>>> getBookings(String tenantId, {DateTime? from, DateTime? to}) async {
    if (await networkInfo.isConnected) {
      try {
        final bookings = await remoteDataSource.getBookings(tenantId, from: from, to: to);
        await localDataSource.cacheBookings(tenantId, bookings);
        return Right(bookings);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      final localBookings = await localDataSource.getBookings(tenantId);
      return Right(localBookings);
    }
  }

  @override
  Future<Either<Failure, List<Booking>>> getCustomerBookings(String tenantId, String customerId) async {
    if (await networkInfo.isConnected) {
      try {
        final bookings = await remoteDataSource.getCustomerBookings(tenantId, customerId);
        // We could also cache these specifically, but for now we rely on the remote fetch
        return Right(bookings);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      // In offline mode, we might want to filter local bookings by customerId
      // For now, return network failure as it's a history fetch
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, Booking>> getBookingDetails(String tenantId, String bookingId) async {
    if (await networkInfo.isConnected) {
      try {
        final booking = await remoteDataSource.getBookingDetails(tenantId, bookingId);
        return Right(booking);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      // Local fetch or cache miss handling
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, Booking>> createBooking(String tenantId, Booking booking) async {
    if (await networkInfo.isConnected) {
      try {
        final newBooking = await remoteDataSource.createBooking(tenantId, booking);
        await localDataSource.saveBooking(tenantId, newBooking);
        return Right(newBooking);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      await localDataSource.saveBooking(tenantId, booking, isSynced: false);
      
      final pendingOp = PendingOperationModel()
        ..feature = 'booking'
        ..type = OperationType.create
        ..entityRemoteId = booking.bookingId
        ..payloadJson = jsonEncode({
          'customer_id': booking.customerId,
          'staff_id': booking.staffId,
          'service_id': booking.serviceId,
          'status': booking.status.name,
          // other fields
        })
        ..createdAt = DateTime.now()
        ..tenantId = tenantId;
      
      await syncRepository.queueOperation(pendingOp);
      
      return Right(booking);
    }
  }

  @override
  Future<Either<Failure, Booking>> updateBooking(String tenantId, Booking booking) async {
    if (await networkInfo.isConnected) {
      try {
        final updatedBooking = await remoteDataSource.updateBooking(tenantId, booking);
        await localDataSource.saveBooking(tenantId, updatedBooking);
        return Right(updatedBooking);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      await localDataSource.saveBooking(tenantId, booking, isSynced: false);
      
      final pendingOp = PendingOperationModel()
        ..feature = 'booking'
        ..type = OperationType.update
        ..entityRemoteId = booking.bookingId
        ..payloadJson = jsonEncode({'status': booking.status.name})
        ..createdAt = DateTime.now()
        ..tenantId = tenantId;
      
      await syncRepository.queueOperation(pendingOp);
      
      return Right(booking);
    }
  }

  @override
  Future<Either<Failure, void>> cancelBooking(String tenantId, String bookingId) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.cancelBooking(tenantId, bookingId);
        await localDataSource.deleteBooking(bookingId);
        return const Right(null);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      await localDataSource.deleteBooking(bookingId);
      
      final pendingOp = PendingOperationModel()
        ..feature = 'booking'
        ..type = OperationType.delete
        ..entityRemoteId = bookingId
        ..payloadJson = '{}'
        ..createdAt = DateTime.now()
        ..tenantId = tenantId;
      
      await syncRepository.queueOperation(pendingOp);
      
      return const Right(null);
    }
  }
}
