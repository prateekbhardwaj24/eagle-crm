import 'package:equatable/equatable.dart';

enum AttendanceStatus { onTime, late, absent, onLeave }

class AttendanceEntry extends Equatable {
  final String id;
  final String staffId;
  final DateTime checkIn;
  final DateTime? checkOut;
  final AttendanceStatus status;
  final double? latitude;
  final double? longitude;

  const AttendanceEntry({
    required this.id,
    required this.staffId,
    required this.checkIn,
    this.checkOut,
    required this.status,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [id, staffId, checkIn, checkOut, status, latitude, longitude];
}
