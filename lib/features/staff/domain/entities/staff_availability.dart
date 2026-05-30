import 'package:equatable/equatable.dart';

enum AvailabilityStatus { available, unavailable, leaveRequest, leaveApproved, leaveRejected }

class StaffAvailability extends Equatable {
  final String id;
  final String staffId;
  final DateTime startTime;
  final DateTime endTime;
  final AvailabilityStatus status;
  final String? reason;

  const StaffAvailability({
    required this.id,
    required this.staffId,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.reason,
  });

  @override
  List<Object?> get props => [id, staffId, startTime, endTime, status, reason];
}
