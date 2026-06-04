import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer.dart';
import 'package:eagle_crm/features/customer/domain/repositories/customer_repository.dart';

@injectable
class AddCustomerUseCase implements UseCase<Customer, AddCustomerParams> {
  final CustomerRepository repository;

  AddCustomerUseCase(this.repository);

  @override
  Future<Either<Failure, Customer>> call(AddCustomerParams params) async {
    return await repository.addCustomer(params.tenantId, params.customer);
  }
}

class AddCustomerParams extends Equatable {
  final String tenantId;
  final Customer customer;

  const AddCustomerParams({required this.tenantId, required this.customer});

  @override
  List<Object?> get props => [tenantId, customer];
}
