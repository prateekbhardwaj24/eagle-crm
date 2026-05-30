import 'package:isar/isar.dart';

part 'pending_operation_model.g.dart';

enum OperationType { create, update, delete }

@collection
class PendingOperationModel {
  Id id = Isar.autoIncrement;

  late String feature; // e.g., 'customer', 'appointment'
  
  @enumerated
  late OperationType type;
  
  late String entityRemoteId;
  late String payloadJson;
  
  late DateTime createdAt;

  @Index()
  late String tenantId;

  PendingOperationModel();
}
