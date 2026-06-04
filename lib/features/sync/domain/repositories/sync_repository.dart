import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/sync/data/models/pending_operation_model.dart';

abstract class SyncRepository {
  Future<void> queueOperation(PendingOperationModel operation);
  Future<List<PendingOperationModel>> getPendingOperations();
  Future<void> removeOperation(int id);
  Future<Either<Failure, void>> pushOperationToServer(PendingOperationModel operation);
  Future<void> syncPendingOperations();
}
