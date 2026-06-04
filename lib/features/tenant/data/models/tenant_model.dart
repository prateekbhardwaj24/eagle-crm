import 'package:isar/isar.dart';
import 'package:eagle_crm/features/tenant/domain/entities/tenant.dart';
import 'package:eagle_crm/features/tenant/domain/entities/tenant_settings.dart';

part 'tenant_model.g.dart';

@collection
class TenantModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String remoteId;

  late String name;
  late String logoUrl;
  
  late TenantSettingsModel settings;

  TenantModel();

  factory TenantModel.fromEntity(Tenant entity) {
    return TenantModel()
      ..remoteId = entity.id
      ..name = entity.name
      ..logoUrl = entity.logoUrl
      ..settings = TenantSettingsModel.fromEntity(entity.settings);
  }

  Tenant toEntity() {
    return Tenant(
      id: remoteId,
      name: name,
      logoUrl: logoUrl,
      settings: settings.toEntity(),
    );
  }
}

@embedded
class TenantSettingsModel {
  late String primaryColor;
  late String secondaryColor;
  late String currency;
  late String timezone;
  late bool enableProductRecommendations;
  late bool enableAttendance;

  TenantSettingsModel();

  factory TenantSettingsModel.fromEntity(TenantSettings entity) {
    return TenantSettingsModel()
      ..primaryColor = entity.primaryColor
      ..secondaryColor = entity.secondaryColor
      ..currency = entity.currency
      ..timezone = entity.timezone
      ..enableProductRecommendations = entity.enableProductRecommendations
      ..enableAttendance = entity.enableAttendance;
  }

  TenantSettings toEntity() {
    return TenantSettings(
      primaryColor: primaryColor,
      secondaryColor: secondaryColor,
      currency: currency,
      timezone: timezone,
      enableProductRecommendations: enableProductRecommendations,
      enableAttendance: enableAttendance,
    );
  }
}
