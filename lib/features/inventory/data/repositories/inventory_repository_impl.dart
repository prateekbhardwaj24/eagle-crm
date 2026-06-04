import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/inventory/domain/entities/inventory_item.dart';
import 'package:eagle_crm/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: InventoryRepository)
class InventoryRepositoryImpl implements InventoryRepository {
  @override
  Future<Either<Failure, List<InventoryItem>>> getInventory(String tenantId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return const Right([]);
  }

  @override
  Future<Either<Failure, void>> updateStock(String tenantId, String itemId, int quantity) async {
    return const Right(null);
  }
}
