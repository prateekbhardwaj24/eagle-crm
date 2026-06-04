import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer.dart';
import 'package:eagle_crm/features/customer/domain/repositories/customer_repository.dart';

@injectable
class GetCustomerDetailsUseCase implements UseCase<Customer, GetCustomerDetailsParams> {
  final CustomerRepository repository;

  GetCustomerDetailsUseCase(this.repository);

  @override
  Future<Either<Failure, Customer>> call(GetCustomerDetailsParams params) async {
    return await repository.getCustomerDetails(params.tenantId, params.customerId);
  }
}

class GetCustomerDetailsParams extends Equatable {
  final String tenantId;
  final String customerId;

  const GetCustomerDetailsParams({required this.tenantId, required this.customerId});

  @override
  List<Object?> get props => [tenantId, customerId];
}
