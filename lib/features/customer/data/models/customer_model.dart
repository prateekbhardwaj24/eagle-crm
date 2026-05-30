import 'package:isar/isar.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer.dart';

part 'customer_model.g.dart';

@collection
class CustomerModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String remoteId;

  late String name;
  late String phone;
  String? email;
  List<String> tags = [];
  DateTime? lastVisit;

  @Index()
  late String tenantId;

  bool isSynced = true;

  CustomerModel();

  factory CustomerModel.fromEntity(Customer entity, String tenantId) {
    return CustomerModel()
      ..remoteId = entity.id
      ..name = entity.name
      ..phone = entity.phone
      ..email = entity.email
      ..tags = entity.tags
      ..lastVisit = entity.lastVisit
      ..tenantId = tenantId;
  }

  Customer toEntity() {
    return Customer(
      id: remoteId,
      name: name,
      phone: phone,
      email: email,
      tags: tags,
      lastVisit: lastVisit,
    );
  }
}
