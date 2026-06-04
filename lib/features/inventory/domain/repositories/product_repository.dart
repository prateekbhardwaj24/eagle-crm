import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/inventory/domain/entities/product.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts(String tenantId);
  Future<Either<Failure, void>> sendProductRecommendation(String tenantId, String customerId, List<String> productIds);
}
