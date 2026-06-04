import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:eagle_crm/features/staff/domain/entities/attendance_entry.dart';
import 'package:eagle_crm/features/staff/domain/entities/leave_request.dart';
import 'package:eagle_crm/features/staff/domain/repositories/staff_repository.dart';
import 'package:eagle_crm/core/services/location_service.dart';
import 'package:injectable/injectable.dart';

// Events
abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();
  @override
  List<Object?> get props => [];
}

class CheckInRequested extends AttendanceEvent {
  final String tenantId;
  final String staffId;
  const CheckInRequested(this.tenantId, this.staffId);
}

class LoadAttendanceHistoryRequested extends AttendanceEvent {
  final String tenantId;
  final String staffId;
  const LoadAttendanceHistoryRequested(this.tenantId, this.staffId);
}

class SubmitLeaveRequested extends AttendanceEvent {
  final String tenantId;
  final LeaveRequest leave;
  const SubmitLeaveRequested(this.tenantId, this.leave);
}

// States
abstract class AttendanceState extends Equatable {
  const AttendanceState();
  @override
  List<Object?> get props => [];
}

class AttendanceInitial extends AttendanceState {}
class AttendanceLoading extends AttendanceState {}
class AttendanceOperationSuccess extends AttendanceState {}
class AttendanceHistoryLoaded extends AttendanceState {
  final List<AttendanceEntry> history;
  const AttendanceHistoryLoaded(this.history);
}
class AttendanceFailure extends AttendanceState {
  final String message;
  const AttendanceFailure(this.message);
}

@injectable
class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final StaffRepository repository;
  final LocationService locationService;

  AttendanceBloc({required this.repository, required this.locationService}) : super(AttendanceInitial()) {
    on<CheckInRequested>(_onCheckIn);
    on<LoadAttendanceHistoryRequested>(_onLoadHistory);
    on<SubmitLeaveRequested>(_onSubmitLeave);
  }

  Future<void> _onCheckIn(CheckInRequested event, Emitter<AttendanceState> emit) async {
    emit(AttendanceLoading());
    try {
      final position = await locationService.getCurrentLocation();
      
      // Geofence check (Mocked center of Salon)
      const salonLat = 12.9716; 
      const salonLng = 77.5946;
      final isInside = locationService.isWithinGeofence(position, salonLat, salonLng, 200); // 200m radius

      if (!isInside) {
        emit(const AttendanceFailure('You are too far from the salon to check in.'));
        return;
      }

      final entry = AttendanceEntry(
        id: '',
        staffId: event.staffId,
        checkIn: DateTime.now(),
        status: AttendanceStatus.onTime,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      final result = await repository.markAttendance(event.tenantId, entry);
      result.fold(
        (failure) => emit(AttendanceFailure(failure.message)),
        (_) => emit(AttendanceOperationSuccess()),
      );
    } catch (e) {
      emit(AttendanceFailure(e.toString()));
    }
  }

  Future<void> _onLoadHistory(LoadAttendanceHistoryRequested event, Emitter<AttendanceState> emit) async {
    emit(AttendanceLoading());
    final result = await repository.getAttendanceHistory(event.tenantId, event.staffId);
    result.fold(
      (failure) => emit(AttendanceFailure(failure.message)),
      (history) => emit(AttendanceHistoryLoaded(history)),
    );
  }

  Future<void> _onSubmitLeave(SubmitLeaveRequested event, Emitter<AttendanceState> emit) async {
    emit(AttendanceLoading());
    final result = await repository.submitLeaveRequest(event.tenantId, event.leave);
    result.fold(
      (failure) => emit(AttendanceFailure(failure.message)),
      (_) => emit(AttendanceOperationSuccess()),
    );
  }
}
