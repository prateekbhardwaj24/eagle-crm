import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:eagle_crm/features/leave/domain/entities/leave_request.dart';
import 'package:eagle_crm/features/leave/domain/repositories/leave_repository.dart';
import 'package:injectable/injectable.dart';

// Events
abstract class LeaveEvent extends Equatable {
  const LeaveEvent();
  @override
  List<Object?> get props => [];
}

class LoadLeaveHistory extends LeaveEvent {
  final String tenantId;
  final String staffId;
  const LoadLeaveHistory(this.tenantId, this.staffId);
}

class RequestLeave extends LeaveEvent {
  final String tenantId;
  final LeaveRequest request;
  const RequestLeave(this.tenantId, this.request);
}

// States
abstract class LeaveState extends Equatable {
  const LeaveState();
  @override
  List<Object?> get props => [];
}

class LeaveInitial extends LeaveState {}
class LeaveLoading extends LeaveState {}
class LeaveHistoryLoaded extends LeaveState {
  final List<LeaveRequest> history;
  const LeaveHistoryLoaded(this.history);
}
class LeaveRequestSuccess extends LeaveState {}
class LeaveFailure extends LeaveState {
  final String message;
  const LeaveFailure(this.message);
}

@injectable
class LeaveBloc extends Bloc<LeaveEvent, LeaveState> {
  final LeaveRepository repository;

  LeaveBloc(this.repository) : super(LeaveInitial()) {
    on<LoadLeaveHistory>(_onLoadHistory);
    on<RequestLeave>(_onRequestLeave);
  }

  Future<void> _onLoadHistory(LoadLeaveHistory event, Emitter<LeaveState> emit) async {
    emit(LeaveLoading());
    final result = await repository.getLeaveHistory(event.tenantId, event.staffId);
    result.fold(
      (failure) => emit(LeaveFailure(failure.message)),
      (history) => emit(LeaveHistoryLoaded(history)),
    );
  }

  Future<void> _onRequestLeave(RequestLeave event, Emitter<LeaveState> emit) async {
    emit(LeaveLoading());
    final result = await repository.submitLeaveRequest(event.tenantId, event.request);
    result.fold(
      (failure) => emit(LeaveFailure(failure.message)),
      (_) => emit(LeaveRequestSuccess()),
    );
  }
}
