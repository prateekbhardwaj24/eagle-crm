import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking_status.dart';
import 'package:eagle_crm/features/booking/domain/repositories/booking_repository.dart';

@injectable
class UpdateBookingStatusUseCase implements UseCase<Booking, UpdateBookingStatusParams> {
  final BookingRepository repository;

  UpdateBookingStatusUseCase(this.repository);

  @override
  Future<Either<Failure, Booking>> call(UpdateBookingStatusParams params) async {
    final updatedBooking = Booking(
      bookingId: params.booking.bookingId,
      customerId: params.booking.customerId,
      staffId: params.booking.staffId,
      serviceId: params.booking.serviceId,
      packageId: params.booking.packageId,
      status: params.newStatus,
      paymentStatus: params.booking.paymentStatus,
      bookingDate: params.booking.bookingDate,
      serviceStartTime: params.booking.serviceStartTime,
      serviceEndTime: params.booking.serviceEndTime,
      feedbackStatus: params.booking.feedbackStatus,
    );
    return await repository.updateBooking(params.tenantId, updatedBooking);
  }
}

class UpdateBookingStatusParams extends Equatable {
  final String tenantId;
  final Booking booking;
  final BookingStatus newStatus;

  const UpdateBookingStatusParams({
    required this.tenantId,
    required this.booking,
    required this.newStatus,
  });

  @override
  List<Object?> get props => [tenantId, booking, newStatus];
}
