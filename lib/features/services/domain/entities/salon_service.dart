import 'package:equatable/equatable.dart';

class SalonService extends Equatable {
  final String id;
  final String name;
  final double price;
  final int durationMinutes;

  const SalonService({
    required this.id,
    required this.name,
    required this.price,
    required this.durationMinutes,
  });

  @override
  List<Object?> get props => [id, name, price, durationMinutes];
}
