import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/booking/domain/repositories/booking_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetBookingDetailsUseCase implements UseCase<Booking, GetBookingDetailsParams> {
  final BookingRepository repository;

  GetBookingDetailsUseCase(this.repository);

  @override
  Future<Either<Failure, Booking>> call(GetBookingDetailsParams params) async {
    return await repository.getBookingDetails(params.tenantId, params.bookingId);
  }
}

class GetBookingDetailsParams extends Equatable {
  final String tenantId;
  final String bookingId;

  const GetBookingDetailsParams({required this.tenantId, required this.bookingId});

  @override
  List<Object?> get props => [tenantId, bookingId];
}
