import 'package:isar/isar.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_member.dart';

part 'staff_model.g.dart';

@collection
class StaffMemberModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String remoteId;

  late String name;
  late String role;
  late String phone;
  bool isActive = true;

  @Index()
  late String tenantId;

  StaffMemberModel();

  factory StaffMemberModel.fromEntity(StaffMember entity, String tenantId) {
    return StaffMemberModel()
      ..remoteId = entity.id
      ..name = entity.name
      ..role = entity.role
      ..phone = entity.phone
      ..isActive = entity.isActive
      ..tenantId = tenantId;
  }

  StaffMember toEntity() {
    return StaffMember(
      id: remoteId,
      name: name,
      role: role,
      phone: phone,
      isActive: isActive,
    );
  }
}
