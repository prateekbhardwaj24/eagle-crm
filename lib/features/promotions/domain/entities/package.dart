import 'package:equatable/equatable.dart';

class CustomerPackage extends Equatable {
  final String id;
  final String customerId;
  final String serviceId;
  final int totalCredits;
  final int usedCredits;
  final DateTime purchaseDate;
  final DateTime expiryDate;

  const CustomerPackage({
    required this.id,
    required this.customerId,
    required this.serviceId,
    required this.totalCredits,
    required this.usedCredits,
    required this.purchaseDate,
    required this.expiryDate,
  });

  bool get isValid => usedCredits < totalCredits && expiryDate.isAfter(DateTime.now());
  int get remainingCredits => totalCredits - usedCredits;

  @override
  List<Object?> get props => [id, customerId, serviceId, totalCredits, usedCredits, purchaseDate, expiryDate];
}
