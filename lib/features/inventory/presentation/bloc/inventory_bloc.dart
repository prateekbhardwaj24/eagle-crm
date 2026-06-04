import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:eagle_crm/features/inventory/domain/entities/inventory_item.dart';
import 'package:eagle_crm/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:injectable/injectable.dart';

// Events
abstract class InventoryEvent extends Equatable {
  const InventoryEvent();
  @override
  List<Object?> get props => [];
}

class LoadInventory extends InventoryEvent {
  final String tenantId;
  const LoadInventory(this.tenantId);
}

// States
abstract class InventoryState extends Equatable {
  const InventoryState();
  @override
  List<Object?> get props => [];
}

class InventoryInitial extends InventoryState {}
class InventoryLoading extends InventoryState {}
class InventoryLoaded extends InventoryState {
  final List<InventoryItem> items;
  const InventoryLoaded(this.items);
}
class InventoryFailure extends InventoryState {
  final String message;
  const InventoryFailure(this.message);
}

@injectable
class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final InventoryRepository repository;

  InventoryBloc(this.repository) : super(InventoryInitial()) {
    on<LoadInventory>(_onLoadInventory);
  }

  Future<void> _onLoadInventory(LoadInventory event, Emitter<InventoryState> emit) async {
    emit(InventoryLoading());
    final result = await repository.getInventory(event.tenantId);
    result.fold(
      (failure) => emit(InventoryFailure(failure.message)),
      (items) => emit(InventoryLoaded(items)),
    );
  }
}
