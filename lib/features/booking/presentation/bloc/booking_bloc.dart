import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking_status.dart';
import 'package:eagle_crm/features/booking/domain/usecases/get_bookings_use_case.dart';
import 'package:eagle_crm/features/booking/domain/usecases/create_booking_use_case.dart';
import 'package:eagle_crm/features/booking/domain/usecases/update_booking_status_use_case.dart';
import 'package:eagle_crm/features/booking/domain/usecases/get_booking_details_use_case.dart';

// Events
abstract class BookingEvent extends Equatable {
  const BookingEvent();
  @override
  List<Object?> get props => [];
}

class LoadBookings extends BookingEvent {
  final String tenantId;
  const LoadBookings(this.tenantId);
  @override
  List<Object?> get props => [tenantId];
}

class AddBooking extends BookingEvent {
  final String tenantId;
  final Booking booking;
  const AddBooking(this.tenantId, this.booking);
  @override
  List<Object?> get props => [tenantId, booking];
}

class UpdateBookingStatusRequested extends BookingEvent {
  final String tenantId;
  final Booking booking;
  final BookingStatus newStatus;
  const UpdateBookingStatusRequested(this.tenantId, this.booking, this.newStatus);
  @override
  List<Object?> get props => [tenantId, booking, newStatus];
}

class LoadBookingDetailsRequested extends BookingEvent {
  final String tenantId;
  final String bookingId;
  const LoadBookingDetailsRequested(this.tenantId, this.bookingId);
  @override
  List<Object?> get props => [tenantId, bookingId];
}

// States
abstract class BookingState extends Equatable {
  const BookingState();
  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {}
class BookingLoading extends BookingState {}
class BookingsLoaded extends BookingState {
  final List<Booking> bookings;
  const BookingsLoaded(this.bookings);
  @override
  List<Object?> get props => [bookings];
}
class BookingDetailsLoaded extends BookingState {
  final Booking booking;
  const BookingDetailsLoaded(this.booking);
  @override
  List<Object?> get props => [booking];
}
class BookingError extends BookingState {
  final String message;
  const BookingError(this.message);
  @override
  List<Object?> get props => [message];
}

@injectable
class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final GetBookingsUseCase _getBookingsUseCase;
  final CreateBookingUseCase _createBookingUseCase;
  final UpdateBookingStatusUseCase _updateBookingStatusUseCase;
  final GetBookingDetailsUseCase _getBookingDetailsUseCase;

  BookingBloc({
    required GetBookingsUseCase getBookingsUseCase,
    required CreateBookingUseCase createBookingUseCase,
    required UpdateBookingStatusUseCase updateBookingStatusUseCase,
    required GetBookingDetailsUseCase getBookingDetailsUseCase,
  })  : _getBookingsUseCase = getBookingsUseCase,
        _createBookingUseCase = createBookingUseCase,
        _updateBookingStatusUseCase = updateBookingStatusUseCase,
        _getBookingDetailsUseCase = getBookingDetailsUseCase,
        super(BookingInitial()) {
    on<LoadBookings>(_onLoadBookings);
    on<AddBooking>(_onAddBooking);
    on<UpdateBookingStatusRequested>(_onUpdateBookingStatus);
    on<LoadBookingDetailsRequested>(_onLoadBookingDetails);
  }

  Future<void> _onLoadBookings(LoadBookings event, Emitter<BookingState> emit) async {
    emit(BookingLoading());
    final result = await _getBookingsUseCase(GetBookingsParams(tenantId: event.tenantId));
    result.fold(
      (failure) => emit(BookingError(failure.message)),
      (bookings) => emit(BookingsLoaded(bookings)),
    );
  }

  Future<void> _onAddBooking(AddBooking event, Emitter<BookingState> emit) async {
    final result = await _createBookingUseCase(CreateBookingParams(tenantId: event.tenantId, booking: event.booking));
    result.fold(
      (failure) => emit(BookingError(failure.message)),
      (_) => add(LoadBookings(event.tenantId)),
    );
  }

  Future<void> _onUpdateBookingStatus(UpdateBookingStatusRequested event, Emitter<BookingState> emit) async {
    final result = await _updateBookingStatusUseCase(UpdateBookingStatusParams(
      tenantId: event.tenantId,
      booking: event.booking,
      newStatus: event.newStatus,
    ));
    result.fold(
      (failure) => emit(BookingError(failure.message)),
      (_) => add(LoadBookings(event.tenantId)),
    );
  }

  Future<void> _onLoadBookingDetails(LoadBookingDetailsRequested event, Emitter<BookingState> emit) async {
    emit(BookingLoading());
    final result = await _getBookingDetailsUseCase(GetBookingDetailsParams(tenantId: event.tenantId, bookingId: event.bookingId));
    result.fold(
      (failure) => emit(BookingError(failure.message)),
      (booking) => emit(BookingDetailsLoaded(booking)),
    );
  }
}
