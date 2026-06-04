import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/promotions/domain/entities/offer.dart';
import 'package:eagle_crm/features/promotions/domain/entities/package.dart';
import 'package:eagle_crm/features/promotions/domain/repositories/promotions_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PromotionsRepository)
class PromotionsRepositoryImpl implements PromotionsRepository {
  @override
  Future<Either<Failure, List<Offer>>> getActiveOffers(String tenantId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return const Right([]);
  }

  @override
  Future<Either<Failure, Offer>> validateOffer(String tenantId, String code) async {
    return Left(ServerFailure(message: 'Invalid Code'));
  }

  @override
  Future<Either<Failure, List<CustomerPackage>>> getCustomerPackages(String tenantId, String customerId) async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, void>> updatePackageUsage(String tenantId, String packageId) async {
    return const Right(null);
  }
}
