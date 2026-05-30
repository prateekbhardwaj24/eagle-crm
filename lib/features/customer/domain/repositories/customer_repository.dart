import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import '../entities/customer.dart';

abstract class CustomerRepository {
  Future<Either<Failure, List<Customer>>> getCustomers(String tenantId);
  Future<Either<Failure, Customer>> addCustomer(String tenantId, Customer customer);
  Future<Either<Failure, Customer>> updateCustomer(String tenantId, Customer customer);
  Future<Either<Failure, void>> deleteCustomer(String tenantId, String customerId);
}
