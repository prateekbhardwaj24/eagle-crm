import 'package:isar/isar.dart';
import 'package:eagle_crm/features/customer/data/models/customer_model.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer.dart';
import 'package:injectable/injectable.dart';

abstract class CustomerLocalDataSource {
  Future<List<Customer>> getCustomers(String tenantId);
  Future<void> cacheCustomers(String tenantId, List<Customer> customers);
  Future<void> saveCustomer(String tenantId, Customer customer, {bool isSynced = true});
  Future<void> deleteCustomer(String customerId);
}

@LazySingleton(as: CustomerLocalDataSource)
class CustomerLocalDataSourceImpl implements CustomerLocalDataSource {
  final Isar isar;

  CustomerLocalDataSourceImpl(this.isar);

  @override
  Future<List<Customer>> getCustomers(String tenantId) async {
    final models = await isar.customerModels.filter().tenantIdEqualTo(tenantId).findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> cacheCustomers(String tenantId, List<Customer> customers) async {
    await isar.writeTxn(() async {
      // Clear existing for this tenant (or perform intelligent merge)
      await isar.customerModels.filter().tenantIdEqualTo(tenantId).deleteAll();
      final models = customers.map((c) => CustomerModel.fromEntity(c, tenantId)).toList();
      await isar.customerModels.putAll(models);
    });
  }

  @override
  Future<void> saveCustomer(String tenantId, Customer customer, {bool isSynced = true}) async {
    await isar.writeTxn(() async {
      final model = CustomerModel.fromEntity(customer, tenantId)..isSynced = isSynced;
      await isar.customerModels.put(model);
    });
  }

  @override
  Future<void> deleteCustomer(String customerId) async {
    await isar.writeTxn(() async {
      await isar.customerModels.filter().remoteIdEqualTo(customerId).deleteFirst();
    });
  }
}
