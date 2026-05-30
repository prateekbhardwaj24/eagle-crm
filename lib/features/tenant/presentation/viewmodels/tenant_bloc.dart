import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:eagle_crm/features/tenant/domain/entities/tenant.dart';
import 'package:eagle_crm/features/tenant/domain/repositories/tenant_repository.dart';

// Events
abstract class TenantEvent extends Equatable {
  const TenantEvent();
  @override
  List<Object?> get props => [];
}

class SelectTenant extends TenantEvent {
  final Tenant tenant;
  const SelectTenant(this.tenant);
  @override
  List<Object?> get props => [tenant];
}

class LoadSavedTenant extends TenantEvent {}

// States
class TenantState extends Equatable {
  final Tenant? selectedTenant;
  final bool isLoading;

  const TenantState({this.selectedTenant, this.isLoading = false});

  @override
  List<Object?> get props => [selectedTenant, isLoading];
}

// BLoC
class TenantBloc extends Bloc<TenantEvent, TenantState> {
  final TenantRepository repository;

  TenantBloc({required this.repository}) : super(const TenantState()) {
    on<SelectTenant>((event, emit) async {
      emit(TenantState(selectedTenant: event.tenant, isLoading: false));
      await repository.saveSelectedTenant(event.tenant);
    });

    on<LoadSavedTenant>((event, emit) async {
      emit(const TenantState(isLoading: true));
      final result = await repository.getSelectedTenant();
      result.fold(
        (failure) => emit(const TenantState(isLoading: false)),
        (tenant) => emit(TenantState(selectedTenant: tenant, isLoading: false)),
      );
    });
  }
}
