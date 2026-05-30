import 'package:equatable/equatable.dart';

class StaffAttendance extends Equatable {
  final String id;
  final String staffId;
  final DateTime checkIn;
  final DateTime? checkOut;

  const StaffAttendance({
    required this.id,
    required this.staffId,
    required this.checkIn,
    this.checkOut,
  });

  @override
  List<Object?> get props => [id, staffId, checkIn, checkOut];
}
