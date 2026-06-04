import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_member.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_performance.dart';
import 'package:eagle_crm/features/staff/domain/usecases/get_staff_use_case.dart';
import 'package:eagle_crm/features/staff/domain/usecases/get_staff_performance_use_case.dart';
import 'package:eagle_crm/features/staff/domain/usecases/get_staff_details_use_case.dart';
import 'package:injectable/injectable.dart';

// Events
abstract class StaffEvent extends Equatable {
  const StaffEvent();
  @override
  List<Object?> get props => [];
}

class LoadStaffRequested extends StaffEvent {
  final String tenantId;
  const LoadStaffRequested(this.tenantId);
}

class LoadStaffPerformanceRequested extends StaffEvent {
  final String tenantId;
  final String staffId;
  const LoadStaffPerformanceRequested(this.tenantId, this.staffId);
}

class LoadStaffDetailsRequested extends StaffEvent {
  final String tenantId;
  final String staffId;
  const LoadStaffDetailsRequested(this.tenantId, this.staffId);
}

class GetStaffRankingsRequested extends StaffEvent {
  final String tenantId;
  const GetStaffRankingsRequested(this.tenantId);
}

// States
abstract class StaffState extends Equatable {
  const StaffState();
  @override
  List<Object?> get props => [];
}

class StaffInitial extends StaffState {}
class StaffLoading extends StaffState {}
class StaffLoaded extends StaffState {
  final List<StaffMember> staff;
  const StaffLoaded(this.staff);
  @override
  List<Object?> get props => [staff];
}
class StaffPerformanceLoaded extends StaffState {
  final StaffPerformanceMetrics performance;
  const StaffPerformanceLoaded(this.performance);
  @override
  List<Object?> get props => [performance];
}
class StaffRankingsLoaded extends StaffState {
  final List<StaffMember> rankings;
  const StaffRankingsLoaded(this.rankings);
  @override
  List<Object?> get props => [rankings];
}
class StaffFailure extends StaffState {
  final String message;
  const StaffFailure(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
@injectable
class StaffBloc extends Bloc<StaffEvent, StaffState> {
  final GetStaffUseCase getStaffUseCase;
  final GetStaffPerformanceUseCase getStaffPerformanceUseCase;

  StaffBloc({
    required this.getStaffUseCase,
    required this.getStaffPerformanceUseCase,
  }) : super(StaffInitial()) {
    on<LoadStaffRequested>(_onLoadStaff);
    on<LoadStaffPerformanceRequested>(_onLoadPerformance);
    on<GetStaffRankingsRequested>(_onGetRankings);
  }

  Future<void> _onLoadStaff(LoadStaffRequested event, Emitter<StaffState> emit) async {
    emit(StaffLoading());
    final result = await getStaffUseCase(event.tenantId);
    result.fold(
      (failure) => emit(StaffFailure(failure.message)),
      (staff) => emit(StaffLoaded(staff)),
    );
  }

  Future<void> _onLoadPerformance(LoadStaffPerformanceRequested event, Emitter<StaffState> emit) async {
    emit(StaffLoading());
    final result = await getStaffPerformanceUseCase(GetStaffPerformanceParams(tenantId: event.tenantId, staffId: event.staffId));
    result.fold(
      (failure) => emit(StaffFailure(failure.message)),
      (performance) => emit(StaffPerformanceLoaded(performance)),
    );
  }

  Future<void> _onGetRankings(GetStaffRankingsRequested event, Emitter<StaffState> emit) async {
    emit(StaffLoading());
    // In a real app, this would be a separate use case or specialized call
    // For now, we fetch all staff and return as a ranked list (mocking ranking)
    final result = await getStaffUseCase(event.tenantId);
    result.fold(
      (failure) => emit(StaffFailure(failure.message)),
      (staff) => emit(StaffRankingsLoaded(staff)),
    );
  }
}
