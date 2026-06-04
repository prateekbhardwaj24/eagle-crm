import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:eagle_crm/features/tenant/domain/entities/tenant.dart';
import 'package:eagle_crm/features/tenant/domain/repositories/tenant_repository.dart';
import 'package:injectable/injectable.dart';

// Events
abstract class TenantEvent extends Equatable {
  const TenantEvent();
  @override
  List<Object?> get props => [];
}

class LoadSavedTenant extends TenantEvent {}

class SelectTenant extends TenantEvent {
  final Tenant tenant;
  const SelectTenant(this.tenant);
  @override
  List<Object?> get props => [tenant];
}

// States
abstract class TenantState extends Equatable {
  final Tenant? selectedTenant;
  const TenantState({this.selectedTenant});
  @override
  List<Object?> get props => [selectedTenant];
}

class TenantInitial extends TenantState {
  const TenantInitial() : super();
}

class TenantLoading extends TenantState {
  const TenantLoading() : super();
}

class TenantLoaded extends TenantState {
  const TenantLoaded(Tenant selectedTenant) : super(selectedTenant: selectedTenant);
}

class TenantError extends TenantState {
  final String message;
  const TenantError(this.message, {Tenant? selectedTenant}) : super(selectedTenant: selectedTenant);
  @override
  List<Object?> get props => [message, selectedTenant];
}

// BLoC
@injectable
class TenantBloc extends Bloc<TenantEvent, TenantState> {
  final TenantRepository repository;

  TenantBloc({required this.repository}) : super(const TenantInitial()) {
    on<LoadSavedTenant>(_onLoadSavedTenant);
    on<SelectTenant>(_onSelectTenant);
  }

  Future<void> _onLoadSavedTenant(LoadSavedTenant event, Emitter<TenantState> emit) async {
    emit(const TenantLoading());
    final result = await repository.getSelectedTenant();
    result.fold(
      (failure) => emit(TenantError(failure.message)),
      (tenant) {
        if (tenant != null) {
          emit(TenantLoaded(tenant));
        } else {
          emit(const TenantInitial());
        }
      },
    );
  }

  Future<void> _onSelectTenant(SelectTenant event, Emitter<TenantState> emit) async {
    emit(const TenantLoading());
    final result = await repository.saveSelectedTenant(event.tenant);
    result.fold(
      (failure) => emit(TenantError(failure.message)),
      (_) => emit(TenantLoaded(event.tenant)),
    );
  }
}
