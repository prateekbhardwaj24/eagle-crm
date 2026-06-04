import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/booking/domain/repositories/booking_repository.dart';

@injectable
class GetBookingsUseCase implements UseCase<List<Booking>, GetBookingsParams> {
  final BookingRepository repository;

  GetBookingsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Booking>>> call(GetBookingsParams params) async {
    return await repository.getBookings(params.tenantId, from: params.from, to: params.to);
  }
}

class GetBookingsParams extends Equatable {
  final String tenantId;
  final DateTime? from;
  final DateTime? to;

  const GetBookingsParams({required this.tenantId, this.from, this.to});

  @override
  List<Object?> get props => [tenantId, from, to];
}
