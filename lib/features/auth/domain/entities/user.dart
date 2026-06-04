import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final String role;
  final List<String> tenantIds;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.tenantIds,
  });

  @override
  List<Object?> get props => [id, email, name, role, tenantIds];
}
