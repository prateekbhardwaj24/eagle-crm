import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/platform/network_info.dart';
import 'package:eagle_crm/features/appointments/domain/entities/appointment.dart';
import 'package:eagle_crm/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:eagle_crm/features/appointments/data/datasources/appointment_remote_data_source.dart';
import 'package:eagle_crm/features/appointments/data/datasources/appointment_local_data_source.dart';
import 'package:eagle_crm/features/sync/domain/repositories/sync_repository.dart';
import 'package:eagle_crm/features/sync/data/models/pending_operation_model.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final AppointmentRemoteDataSource remoteDataSource;
  final AppointmentLocalDataSource localDataSource;
  final SyncRepository syncRepository;
  final NetworkInfo networkInfo;

  AppointmentRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.syncRepository,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Appointment>>> getAppointments(String tenantId, {DateTime? from, DateTime? to}) async {
    if (await networkInfo.isConnected) {
      try {
        final appointments = await remoteDataSource.getAppointments(tenantId, from: from, to: to);
        await localDataSource.cacheAppointments(tenantId, appointments);
        return Right(appointments);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      final localAppointments = await localDataSource.getAppointments(tenantId);
      return Right(localAppointments);
    }
  }

  @override
  Future<Either<Failure, Appointment>> createAppointment(String tenantId, Appointment appointment) async {
    if (await networkInfo.isConnected) {
      try {
        final newAppointment = await remoteDataSource.createAppointment(tenantId, appointment);
        await localDataSource.saveAppointment(tenantId, newAppointment);
        return Right(newAppointment);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      await localDataSource.saveAppointment(tenantId, appointment, isSynced: false);
      
      final pendingOp = PendingOperationModel()
        ..feature = 'appointment'
        ..type = OperationType.create
        ..entityRemoteId = appointment.id
        ..payloadJson = jsonEncode({
          'customer_id': appointment.customerId,
          'staff_id': appointment.staffId,
          'service_id': appointment.serviceId,
          'start_time': appointment.startTime.toIso8601String(),
          'duration_minutes': appointment.durationMinutes,
          'status': appointment.status.name,
        })
        ..createdAt = DateTime.now()
        ..tenantId = tenantId;
      
      await syncRepository.queueOperation(pendingOp);
      
      return Right(appointment);
    }
  }

  @override
  Future<Either<Failure, Appointment>> updateAppointment(String tenantId, Appointment appointment) async {
    if (await networkInfo.isConnected) {
      try {
        final updatedAppointment = await remoteDataSource.updateAppointment(tenantId, appointment);
        await localDataSource.saveAppointment(tenantId, updatedAppointment);
        return Right(updatedAppointment);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      await localDataSource.saveAppointment(tenantId, appointment, isSynced: false);
      
      final pendingOp = PendingOperationModel()
        ..feature = 'appointment'
        ..type = OperationType.update
        ..entityRemoteId = appointment.id
        ..payloadJson = jsonEncode({
          'status': appointment.status.name,
          // Add other fields as needed
        })
        ..createdAt = DateTime.now()
        ..tenantId = tenantId;
      
      await syncRepository.queueOperation(pendingOp);
      
      return Right(appointment);
    }
  }

  @override
  Future<Either<Failure, void>> cancelAppointment(String tenantId, String appointmentId) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.cancelAppointment(tenantId, appointmentId);
        await localDataSource.deleteAppointment(appointmentId);
        return const Right(null);
      } catch (e) {
        return Left(ServerFailure(e.toString()));
      }
    } else {
      await localDataSource.deleteAppointment(appointmentId);
      
      final pendingOp = PendingOperationModel()
        ..feature = 'appointment'
        ..type = OperationType.delete
        ..entityRemoteId = appointmentId
        ..payloadJson = '{}'
        ..createdAt = DateTime.now()
        ..tenantId = tenantId;
      
      await syncRepository.queueOperation(pendingOp);
      
      return const Right(null);
    }
  }
}
