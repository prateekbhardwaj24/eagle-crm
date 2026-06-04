import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/services/domain/entities/service_item.dart';

abstract class ServiceRepository {
  Future<Either<Failure, List<ServiceItem>>> getServices(String tenantId);
  Future<Either<Failure, ServiceItem>> addService(String tenantId, ServiceItem service);
  Future<Either<Failure, ServiceItem>> updateService(String tenantId, ServiceItem service);
  Future<Either<Failure, void>> deleteService(String tenantId, String serviceId);
}
