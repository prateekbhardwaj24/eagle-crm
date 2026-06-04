import 'package:dio/dio.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer_image.dart';
import 'package:eagle_crm/features/customer/domain/entities/feedback.dart';
import 'package:injectable/injectable.dart';

abstract class CustomerRemoteDataSource {
  Future<List<Customer>> getCustomers(String tenantId);
  Future<Customer> getCustomerDetails(String tenantId, String customerId);
  Future<Customer> addCustomer(String tenantId, Customer customer);
  Future<Customer> updateCustomer(String tenantId, Customer customer);
  Future<void> deleteCustomer(String tenantId, String customerId);
  Future<List<CustomerImage>> getCustomerImages(String tenantId, String customerId);
  Future<CustomerImage> saveImageMetadata(String tenantId, String customerId, CustomerImage image);
  Future<List<CustomerFeedback>> getCustomerFeedback(String tenantId, String customerId);
  Future<CustomerFeedback> submitFeedback(String tenantId, CustomerFeedback feedback);
}

@LazySingleton(as: CustomerRemoteDataSource)
class CustomerRemoteDataSourceImpl implements CustomerRemoteDataSource {
  final Dio dio;

  CustomerRemoteDataSourceImpl(this.dio);
  
  // ... existing methods ...

  @override
  Future<List<CustomerImage>> getCustomerImages(String tenantId, String customerId) async {
    // In a real app: final response = await dio.get('/tenants/$tenantId/customers/$customerId/images');
    // Mocking for now
    await Future.delayed(const Duration(milliseconds: 500));
    return [];
  }

  @override
  Future<CustomerImage> saveImageMetadata(String tenantId, String customerId, CustomerImage image) async {
    // In a real app: final response = await dio.post('/tenants/$tenantId/customers/$customerId/images', data: ...);
    return image;
  }

  @override
  Future<List<CustomerFeedback>> getCustomerFeedback(String tenantId, String customerId) async {
    // In a real app: final response = await dio.get('/tenants/$tenantId/customers/$customerId/feedback');
    await Future.delayed(const Duration(milliseconds: 500));
    return [];
  }

  @override
  Future<CustomerFeedback> submitFeedback(String tenantId, CustomerFeedback feedback) async {
    // In a real app: final response = await dio.post('/tenants/$tenantId/customers/${feedback.customerId}/feedback', data: ...);
    return feedback;
  }

  @override
  Future<List<Customer>> getCustomers(String tenantId) async {
    final response = await dio.get('/tenants/$tenantId/customers');
    return (response.data as List).map((json) => _mapJsonToCustomer(json)).toList();
  }

  @override
  Future<Customer> getCustomerDetails(String tenantId, String customerId) async {
    final response = await dio.get('/tenants/$tenantId/customers/$customerId');
    return _mapJsonToCustomer(response.data);
  }

  @override
  Future<Customer> addCustomer(String tenantId, Customer customer) async {
    final response = await dio.post('/tenants/$tenantId/customers', data: _mapCustomerToJson(customer));
    return _mapJsonToCustomer(response.data);
  }

  @override
  Future<Customer> updateCustomer(String tenantId, Customer customer) async {
    final response = await dio.patch('/tenants/$tenantId/customers/${customer.id}', data: _mapCustomerToJson(customer));
    return _mapJsonToCustomer(response.data);
  }

  @override
  Future<void> deleteCustomer(String tenantId, String customerId) async {
    await dio.delete('/tenants/$tenantId/customers/$customerId');
  }

  Customer _mapJsonToCustomer(Map<String, dynamic> json) {
    return Customer(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      tags: List<String>.from(json['tags'] ?? []),
      lastVisit: json['last_visit'] != null ? DateTime.parse(json['last_visit']) : null,
    );
  }

  Map<String, dynamic> _mapCustomerToJson(Customer customer) {
    return {
      'name': customer.name,
      'phone': customer.phone,
      'email': customer.email,
      'tags': customer.tags,
    };
  }
}
