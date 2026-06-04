import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';

abstract class BookingRepository {
  Future<Either<Failure, List<Booking>>> getBookings(String tenantId, {DateTime? from, DateTime? to});
  Future<Either<Failure, List<Booking>>> getCustomerBookings(String tenantId, String customerId);
  Future<Either<Failure, Booking>> getBookingDetails(String tenantId, String bookingId);
  Future<Either<Failure, Booking>> createBooking(String tenantId, Booking booking);
  Future<Either<Failure, Booking>> updateBooking(String tenantId, Booking booking);
  Future<Either<Failure, void>> cancelBooking(String tenantId, String bookingId);
}
