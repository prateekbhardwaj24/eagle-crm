import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final List<String> tags;
  final DateTime? lastVisit;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.tags = const [],
    this.lastVisit,
  });

  @override
  List<Object?> get props => [id, name, phone, email, tags, lastVisit];
}
