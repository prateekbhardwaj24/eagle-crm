import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/promotions/domain/entities/offer.dart';
import 'package:eagle_crm/features/promotions/domain/entities/package.dart';

abstract class PromotionsRepository {
  Future<Either<Failure, List<Offer>>> getActiveOffers(String tenantId);
  Future<Either<Failure, Offer>> validateOffer(String tenantId, String code);
  Future<Either<Failure, List<CustomerPackage>>> getCustomerPackages(String tenantId, String customerId);
  Future<Either<Failure, void>> updatePackageUsage(String tenantId, String packageId);
}
