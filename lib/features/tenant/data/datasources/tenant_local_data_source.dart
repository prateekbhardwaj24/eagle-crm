import 'package:isar/isar.dart';
import 'package:eagle_crm/features/tenant/data/models/tenant_model.dart';
import 'package:eagle_crm/features/tenant/domain/entities/tenant.dart';

abstract class TenantLocalDataSource {
  Future<void> saveTenants(List<Tenant> tenants);
  Future<List<Tenant>> getTenants();
  Future<void> saveSelectedTenant(Tenant tenant);
  Future<Tenant?> getSelectedTenant();
}

class TenantLocalDataSourceImpl implements TenantLocalDataSource {
  final Isar isar;
  static const String _selectedTenantKey = 'selected_tenant';

  TenantLocalDataSourceImpl(this.isar);

  @override
  Future<void> saveTenants(List<Tenant> tenants) async {
    await isar.writeTxn(() async {
      final models = tenants.map((t) => TenantModel.fromEntity(t)).toList();
      await isar.tenantModels.putAll(models);
    });
  }

  @override
  Future<List<Tenant>> getTenants() async {
    final models = await isar.tenantModels.where().findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> saveSelectedTenant(Tenant tenant) async {
    await isar.writeTxn(() async {
      // We can use a specific ID or a flag to mark the selected one
      // For simplicity in V1, let's just clear and put the selected one in a specific place
      // Or use a separate small collection/meta table
      final model = TenantModel.fromEntity(tenant)..remoteId = _selectedTenantKey;
      await isar.tenantModels.put(model);
    });
  }

  @override
  Future<Tenant?> getSelectedTenant() async {
    final model = await isar.tenantModels.filter().remoteIdEqualTo(_selectedTenantKey).findFirst();
    return model?.toEntity();
  }
}
