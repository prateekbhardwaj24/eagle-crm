import 'package:isar/isar.dart';
import 'package:eagle_crm/features/staff/data/models/staff_model.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_member.dart';
import 'package:injectable/injectable.dart';

abstract class StaffLocalDataSource {
  Future<void> cacheStaff(String tenantId, List<StaffMember> staff);
  Future<List<StaffMember>> getStaff(String tenantId);
  Future<void> saveStaffMember(String tenantId, StaffMember staff);
  Future<void> deleteStaffMember(String staffId);
}

@LazySingleton(as: StaffLocalDataSource)
class StaffLocalDataSourceImpl implements StaffLocalDataSource {
  final Isar isar;

  StaffLocalDataSourceImpl(this.isar);

  @override
  Future<void> cacheStaff(String tenantId, List<StaffMember> staff) async {
    await isar.writeTxn(() async {
      await isar.staffMemberModels.filter().tenantIdEqualTo(tenantId).deleteAll();
      final models = staff.map((s) => StaffMemberModel.fromEntity(s, tenantId)).toList();
      await isar.staffMemberModels.putAll(models);
    });
  }

  @override
  Future<List<StaffMember>> getStaff(String tenantId) async {
    final models = await isar.staffMemberModels.filter().tenantIdEqualTo(tenantId).findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> saveStaffMember(String tenantId, StaffMember staff) async {
    await isar.writeTxn(() async {
      final model = StaffMemberModel.fromEntity(staff, tenantId);
      await isar.staffMemberModels.put(model);
    });
  }

  @override
  Future<void> deleteStaffMember(String staffId) async {
    await isar.writeTxn(() async {
      await isar.staffMemberModels.filter().remoteIdEqualTo(staffId).deleteFirst();
    });
  }
}
