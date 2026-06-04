import 'package:equatable/equatable.dart';

enum LeaveType { sick, casual, unpaid, annual }
enum LeaveStatus { pending, approved, rejected }

class LeaveRequest extends Equatable {
  final String id;
  final String staffId;
  final DateTime startDate;
  final DateTime endDate;
  final LeaveType type;
  final LeaveStatus status;
  final String reason;

  const LeaveRequest({
    required this.id,
    required this.staffId,
    required this.startDate,
    required this.endDate,
    required this.type,
    required this.status,
    required this.reason,
  });

  @override
  List<Object?> get props => [id, staffId, startDate, endDate, type, status, reason];
}
