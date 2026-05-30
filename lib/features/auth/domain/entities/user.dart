import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final List<String> tenantIds;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.tenantIds,
  });

  @override
  List<Object?> get props => [id, email, name, tenantIds];
}
