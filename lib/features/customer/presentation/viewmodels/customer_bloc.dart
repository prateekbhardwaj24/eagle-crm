import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:eagle_crm/features/customer/domain/repositories/customer_repository.dart';
import 'package:eagle_crm/features/customer/domain/entities/customer.dart';

// Events
abstract class CustomerEvent extends Equatable {
  const CustomerEvent();
  @override
  List<Object?> get props => [];
}

class LoadCustomers extends CustomerEvent {
  final String tenantId;
  const LoadCustomers(this.tenantId);
}

class AddCustomerRequested extends CustomerEvent {
  final String tenantId;
  final Customer customer;
  const AddCustomerRequested(this.tenantId, this.customer);
}

// States
abstract class CustomerState extends Equatable {
  const CustomerState();
  @override
  List<Object?> get props => [];
}

class CustomerInitial extends CustomerState {}
class CustomerLoading extends CustomerState {}
class CustomersLoaded extends CustomerState {
  final List<Customer> customers;
  const CustomersLoaded(this.customers);
}
class CustomerOperationSuccess extends CustomerState {}
class CustomerFailure extends CustomerState {
  final String message;
  const CustomerFailure(this.message);
}

// BLoC
class CustomerBloc extends Bloc<CustomerEvent, CustomerState> {
  final CustomerRepository repository;

  CustomerBloc({required this.repository}) : super(CustomerInitial()) {
    on<LoadCustomers>(_onLoadCustomers);
    on<AddCustomerRequested>(_onAddCustomerRequested);
  }

  Future<void> _onLoadCustomers(LoadCustomers event, Emitter<CustomerState> emit) async {
    emit(CustomerLoading());
    final result = await repository.getCustomers(event.tenantId);
    result.fold(
      (failure) => emit(CustomerFailure(failure.message)),
      (customers) => emit(CustomersLoaded(customers)),
    );
  }

  Future<void> _onAddCustomerRequested(AddCustomerRequested event, Emitter<CustomerState> emit) async {
    final result = await repository.addCustomer(event.tenantId, event.customer);
    result.fold(
      (failure) => emit(CustomerFailure(failure.message)),
      (_) => add(LoadCustomers(event.tenantId)),
    );
  }
}
