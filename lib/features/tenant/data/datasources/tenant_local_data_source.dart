import 'package:isar/isar.dart';
import 'package:eagle_crm/features/tenant/data/models/tenant_model.dart';
import 'package:injectable/injectable.dart';

abstract class TenantLocalDataSource {
  Future<void> saveTenants(List<TenantModel> tenants);
  Future<List<TenantModel>> getTenants();
  Future<void> saveSelectedTenant(TenantModel tenant);
  Future<TenantModel?> getSelectedTenant();
}

@LazySingleton(as: TenantLocalDataSource)
class TenantLocalDataSourceImpl implements TenantLocalDataSource {
  final Isar isar;
  static const String _selectedTenantKey = 'selected_tenant';

  TenantLocalDataSourceImpl(this.isar);

  @override
  Future<void> saveTenants(List<TenantModel> tenants) async {
    await isar.writeTxn(() async {
      await isar.tenantModels.putAll(tenants);
    });
  }

  @override
  Future<List<TenantModel>> getTenants() async {
    return await isar.tenantModels.where().findAll();
  }

  @override
  Future<void> saveSelectedTenant(TenantModel tenant) async {
    await isar.writeTxn(() async {
      final model = tenant..remoteId = _selectedTenantKey;
      await isar.tenantModels.put(model);
    });
  }

  @override
  Future<TenantModel?> getSelectedTenant() async {
    return await isar.tenantModels.filter().remoteIdEqualTo(_selectedTenantKey).findFirst();
  }
}
