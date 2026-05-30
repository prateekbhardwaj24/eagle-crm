import 'package:equatable/equatable.dart';

class ServiceItem extends Equatable {
  final String id;
  final String name;
  final String category;
  final int durationMinutes;
  final double basePrice;
  final String? description;

  const ServiceItem({
    required this.id,
    required this.name,
    required this.category,
    required this.durationMinutes,
    required this.basePrice,
    this.description,
  });

  @override
  List<Object?> get props => [id, name, category, durationMinutes, basePrice, description];
}
