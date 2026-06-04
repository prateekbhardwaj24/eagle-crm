import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/customer/domain/repositories/customer_repository.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class GetCustomerHistoryUseCase implements UseCase<List<Booking>, GetCustomerHistoryParams> {
  final CustomerRepository repository;

  GetCustomerHistoryUseCase(this.repository);

  @override
  Future<Either<Failure, List<Booking>>> call(GetCustomerHistoryParams params) async {
    return await repository.getCustomerHistory(params.tenantId, params.customerId);
  }
}

class GetCustomerHistoryParams extends Equatable {
  final String tenantId;
  final String customerId;

  const GetCustomerHistoryParams({required this.tenantId, required this.customerId});

  @override
  List<Object?> get props => [tenantId, customerId];
}
