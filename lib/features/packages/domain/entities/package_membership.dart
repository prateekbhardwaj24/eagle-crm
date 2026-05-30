import 'package:equatable/equatable.dart';

class PackageMembership extends Equatable {
  final String id;
  final String customerId;
  final String packageName;
  final int totalSessions;
  final int remainingSessions;
  final DateTime expiryDate;

  const PackageMembership({
    required this.id,
    required this.customerId,
    required this.packageName,
    required this.totalSessions,
    required this.remainingSessions,
    required this.expiryDate,
  });

  @override
  List<Object?> get props => [id, customerId, packageName, totalSessions, remainingSessions, expiryDate];
}
