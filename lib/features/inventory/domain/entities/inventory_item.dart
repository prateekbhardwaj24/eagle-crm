import 'package:equatable/equatable.dart';

class InventoryItem extends Equatable {
  final String id;
  final String name;
  final int quantity;
  final double unitPrice;

  const InventoryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  @override
  List<Object?> get props => [id, name, quantity, unitPrice];
}
