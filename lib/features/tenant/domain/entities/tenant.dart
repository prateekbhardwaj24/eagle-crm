import 'package:equatable/equatable.dart';
import 'package:eagle_crm/features/tenant/domain/entities/tenant_settings.dart';

class Tenant extends Equatable {
  final String id;
  final String name;
  final String logoUrl;
  final TenantSettings settings;

  const Tenant({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.settings,
  });

  @override
  List<Object?> get props => [id, name, logoUrl, settings];
}
