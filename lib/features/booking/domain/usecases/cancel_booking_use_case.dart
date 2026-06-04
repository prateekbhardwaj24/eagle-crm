import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/booking/domain/repositories/booking_repository.dart';

@injectable
class CancelBookingUseCase implements UseCase<void, CancelBookingParams> {
  final BookingRepository repository;

  CancelBookingUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(CancelBookingParams params) async {
    return await repository.cancelBooking(params.tenantId, params.bookingId);
  }
}

class CancelBookingParams extends Equatable {
  final String tenantId;
  final String bookingId;

  const CancelBookingParams({required this.tenantId, required this.bookingId});

  @override
  List<Object?> get props => [tenantId, bookingId];
}
