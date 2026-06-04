import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/network/network_info.dart';
import 'package:eagle_crm/features/inventory/domain/entities/product.dart';
import 'package:eagle_crm/features/inventory/domain/repositories/product_repository.dart';
import 'package:eagle_crm/features/inventory/data/datasources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Product>>> getProducts(String tenantId) async {
    if (await networkInfo.isConnected) {
      try {
        final products = await remoteDataSource.getProducts(tenantId);
        return Right(products);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> sendProductRecommendation(String tenantId, String customerId, List<String> productIds) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.sendProductRecommendation(tenantId, customerId, productIds);
        return const Right(null);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }
}


