import 'package:equatable/equatable.dart';

enum DiscountType { percentage, flat }

class Offer extends Equatable {
  final String id;
  final String code;
  final DiscountType type;
  final double value;
  final DateTime expiryDate;
  final bool isActive;

  const Offer({
    required this.id,
    required this.code,
    required this.type,
    required this.value,
    required this.expiryDate,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [id, code, type, value, expiryDate, isActive];

  double calculateDiscount(double amount) {
    if (type == DiscountType.percentage) {
      return (amount * value) / 100;
    } else {
      return value > amount ? amount : value;
    }
  }
}
