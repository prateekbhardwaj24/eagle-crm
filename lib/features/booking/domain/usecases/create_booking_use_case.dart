import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/booking/domain/repositories/booking_repository.dart';

@injectable
class CreateBookingUseCase implements UseCase<Booking, CreateBookingParams> {
  final BookingRepository repository;

  CreateBookingUseCase(this.repository);

  @override
  Future<Either<Failure, Booking>> call(CreateBookingParams params) async {
    return await repository.createBooking(params.tenantId, params.booking);
  }
}

class CreateBookingParams extends Equatable {
  final String tenantId;
  final Booking booking;

  const CreateBookingParams({required this.tenantId, required this.booking});

  @override
  List<Object?> get props => [tenantId, booking];
}
