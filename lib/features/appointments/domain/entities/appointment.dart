import 'package:equatable/equatable.dart';

enum AppointmentStatus { pending, confirmed, completed, noShow, cancelled }

class Appointment extends Equatable {
  final String id;
  final String customerId;
  final String staffId;
  final String serviceId;
  final DateTime startTime;
  final int durationMinutes;
  final AppointmentStatus status;

  const Appointment({
    required this.id,
    required this.customerId,
    required this.staffId,
    required this.serviceId,
    required this.startTime,
    required this.durationMinutes,
    required this.status,
  });

  @override
  List<Object?> get props => [id, customerId, staffId, serviceId, startTime, durationMinutes, status];
}
