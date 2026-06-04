import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer_image.dart';
import 'package:eagle_crm/features/customer/domain/entities/feedback.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';

abstract class CustomerRepository {
  Future<Either<Failure, List<Customer>>> getCustomers(String tenantId);
  Future<Either<Failure, Customer>> getCustomerDetails(String tenantId, String customerId);
  Future<Either<Failure, Customer>> addCustomer(String tenantId, Customer customer);
  Future<Either<Failure, Customer>> updateCustomer(String tenantId, Customer customer);
  Future<Either<Failure, void>> deleteCustomer(String tenantId, String customerId);
  Future<Either<Failure, List<Booking>>> getCustomerHistory(String tenantId, String customerId);
  
  // Image methods
  Future<Either<Failure, List<CustomerImage>>> getCustomerImages(String tenantId, String customerId);
  Future<Either<Failure, CustomerImage>> uploadCustomerImage({
    required String tenantId,
    required String customerId,
    required File imageFile,
    required ImageType type,
    String? bookingId,
    String? notes,
  });

  // Feedback methods
  Future<Either<Failure, List<CustomerFeedback>>> getCustomerFeedback(String tenantId, String customerId);
  Future<Either<Failure, CustomerFeedback>> submitFeedback(String tenantId, CustomerFeedback feedback);
}
