import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/booking/domain/repositories/booking_repository.dart';

@injectable
class UpdateBookingUseCase implements UseCase<Booking, UpdateBookingParams> {
  final BookingRepository repository;

  UpdateBookingUseCase(this.repository);

  @override
  Future<Either<Failure, Booking>> call(UpdateBookingParams params) async {
    return await repository.updateBooking(params.tenantId, params.booking);
  }
}

class UpdateBookingParams extends Equatable {
  final String tenantId;
  final Booking booking;

  const UpdateBookingParams({required this.tenantId, required this.booking});

  @override
  List<Object?> get props => [tenantId, booking];
}
