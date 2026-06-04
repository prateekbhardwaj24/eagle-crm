import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/features/dashboard/domain/entities/dashboard_stats.dart';
import 'package:eagle_crm/features/dashboard/domain/usecases/get_dashboard_stats_use_case.dart';

// Events
abstract class DashboardEvent extends Equatable {
  const DashboardEvent();
  @override
  List<Object?> get props => [];
}

class LoadDashboardData extends DashboardEvent {
  final String tenantId;
  const LoadDashboardData(this.tenantId);
  @override
  List<Object?> get props => [tenantId];
}

class RefreshDashboard extends DashboardEvent {
  final String tenantId;
  const RefreshDashboard(this.tenantId);
  @override
  List<Object?> get props => [tenantId];
}

// States
abstract class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardStats stats;
  const DashboardLoaded(this.stats);
  @override
  List<Object?> get props => [stats];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
@injectable
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetDashboardStatsUseCase _getDashboardStatsUseCase;

  DashboardBloc({
    required GetDashboardStatsUseCase getDashboardStatsUseCase,
  })  : _getDashboardStatsUseCase = getDashboardStatsUseCase,
        super(DashboardInitial()) {
    on<LoadDashboardData>(_onLoadDashboardData);
    on<RefreshDashboard>(_onRefreshDashboard);
  }

  Future<void> _onLoadDashboardData(LoadDashboardData event, Emitter<DashboardState> emit) async {
    emit(DashboardLoading());
    final result = await _getDashboardStatsUseCase(event.tenantId);
    result.fold(
      (failure) => emit(DashboardError(failure.message)),
      (stats) => emit(DashboardLoaded(stats)),
    );
  }

  Future<void> _onRefreshDashboard(RefreshDashboard event, Emitter<DashboardState> emit) async {
    final result = await _getDashboardStatsUseCase(event.tenantId);
    result.fold(
      (failure) => emit(DashboardError(failure.message)),
      (stats) => emit(DashboardLoaded(stats)),
    );
  }
}
