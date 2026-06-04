import 'package:equatable/equatable.dart';

class SalonPackage extends Equatable {
  final String id;
  final String name;
  final List<String> serviceIds;
  final double price;

  const SalonPackage({
    required this.id,
    required this.name,
    required this.serviceIds,
    required this.price,
  });

  @override
  List<Object?> get props => [id, name, serviceIds, price];
}
