import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:eagle_crm/features/sync/domain/repositories/sync_repository.dart';
import 'package:isar/isar.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/sync/data/models/pending_operation_model.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: SyncRepository)
class SyncRepositoryImpl implements SyncRepository {
  final Isar isar;
  final Dio dio;

  SyncRepositoryImpl({required this.isar, required this.dio});

  @override
  Future<void> queueOperation(PendingOperationModel operation) async {
    await isar.writeTxn(() async {
      await isar.pendingOperationModels.put(operation);
    });
  }

  @override
  Future<List<PendingOperationModel>> getPendingOperations() async {
    return await isar.pendingOperationModels.where().sortByCreatedAt().findAll();
  }

  @override
  Future<void> removeOperation(int id) async {
    await isar.writeTxn(() async {
      await isar.pendingOperationModels.delete(id);
    });
  }

  @override
  Future<Either<Failure, void>> pushOperationToServer(PendingOperationModel operation) async {
    try {
      final payload = jsonDecode(operation.payloadJson);
      final tenantId = operation.tenantId;
      final remoteId = operation.entityRemoteId;

      Response response;
      
      switch (operation.feature) {
        case 'customer':
          if (operation.type == OperationType.create) {
            response = await dio.post('/tenants/$tenantId/customers', data: payload);
          } else if (operation.type == OperationType.update) {
            response = await dio.patch('/tenants/$tenantId/customers/$remoteId', data: payload);
          } else {
            response = await dio.delete('/tenants/$tenantId/customers/$remoteId');
          }
          break;
        
        case 'appointment':
          if (operation.type == OperationType.create) {
            response = await dio.post('/tenants/$tenantId/appointments', data: payload);
          } else if (operation.type == OperationType.update) {
            response = await dio.patch('/tenants/$tenantId/appointments/$remoteId', data: payload);
          } else {
            response = await dio.delete('/tenants/$tenantId/appointments/$remoteId');
          }
          break;

        case 'attendance':
           response = await dio.post('/tenants/$tenantId/staff/$remoteId/attendance', data: payload);
           break;

        default:
          return Left(ServerFailure(message: 'Unknown feature: ${operation.feature}'));
      }

      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        return const Right(null);
      } else {
        return Left(ServerFailure(message: 'Server returned ${response.statusCode}'));
      }
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<void> syncPendingOperations() async {
    final pending = await getPendingOperations();
    for (var op in pending) {
      final result = await pushOperationToServer(op);
      result.fold(
        (failure) {}, // Handle failure silently or log
        (_) => removeOperation(op.id),
      );
    }
  }
}

