import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/inventory/domain/entities/inventory_item.dart';

abstract class InventoryRepository {
  Future<Either<Failure, List<InventoryItem>>> getInventory(String tenantId);
  Future<Either<Failure, void>> updateStock(String tenantId, String itemId, int quantity);
}
