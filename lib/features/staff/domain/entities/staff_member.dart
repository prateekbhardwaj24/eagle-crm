import 'package:equatable/equatable.dart';

class StaffMember extends Equatable {
  final String id;
  final String name;
  final String role;
  final String phone;
  final bool isActive;

  const StaffMember({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [id, name, role, phone, isActive];
}
