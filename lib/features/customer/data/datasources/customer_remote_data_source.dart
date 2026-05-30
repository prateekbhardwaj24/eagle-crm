import 'package:dio/dio.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer.dart';

abstract class CustomerRemoteDataSource {
  Future<List<Customer>> getCustomers(String tenantId);
  Future<Customer> addCustomer(String tenantId, Customer customer);
  Future<Customer> updateCustomer(String tenantId, Customer customer);
  Future<void> deleteCustomer(String tenantId, String customerId);
}

class CustomerRemoteDataSourceImpl implements CustomerRemoteDataSource {
  final Dio dio;

  CustomerRemoteDataSourceImpl(this.dio);

  @override
  Future<List<Customer>> getCustomers(String tenantId) async {
    final response = await dio.get('/tenants/$tenantId/customers');
    return (response.data as List).map((json) => _mapJsonToCustomer(json)).toList();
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
