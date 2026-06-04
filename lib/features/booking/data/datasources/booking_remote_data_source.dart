import 'package:dio/dio.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking_status.dart';
import 'package:eagle_crm/features/booking/domain/entities/payment_status.dart';
import 'package:injectable/injectable.dart';

abstract class BookingRemoteDataSource {
  Future<List<Booking>> getBookings(String tenantId, {DateTime? from, DateTime? to});
  Future<List<Booking>> getCustomerBookings(String tenantId, String customerId);
  Future<Booking> getBookingDetails(String tenantId, String bookingId);
  Future<Booking> createBooking(String tenantId, Booking booking);
  Future<Booking> updateBooking(String tenantId, Booking booking);
  Future<void> cancelBooking(String tenantId, String bookingId);
}

@LazySingleton(as: BookingRemoteDataSource)
class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  final Dio dio;

  BookingRemoteDataSourceImpl(this.dio);

  @override
  Future<List<Booking>> getBookings(String tenantId, {DateTime? from, DateTime? to}) async {
    // ... existing mock implementation ...
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Booking(
        bookingId: 'b-001',
        customerId: 'c-001',
        staffId: 's-001',
        serviceId: 'ser-001',
        status: BookingStatus.confirmed,
        paymentStatus: PaymentStatus.paid,
        bookingDate: DateTime.now(),
        serviceStartTime: DateTime.now().add(const Duration(hours: 1)),
        serviceEndTime: DateTime.now().add(const Duration(hours: 2)),
        feedbackStatus: 'none',
      ),
    ];
  }

  @override
  Future<List<Booking>> getCustomerBookings(String tenantId, String customerId) async {
    // In a real app: final response = await dio.get('/tenants/$tenantId/customers/$customerId/bookings');
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Booking(
        bookingId: 'hist-001',
        customerId: customerId,
        staffId: 's-002',
        serviceId: 'ser-002',
        status: BookingStatus.serviceCompleted,
        paymentStatus: PaymentStatus.paid,
        bookingDate: DateTime.now().subtract(const Duration(days: 7)),
        serviceStartTime: DateTime.now().subtract(const Duration(days: 7, hours: 2)),
        serviceEndTime: DateTime.now().subtract(const Duration(days: 7, hours: 1)),
        feedbackStatus: 'submitted',
      ),
      Booking(
        bookingId: 'hist-002',
        customerId: customerId,
        staffId: 's-001',
        serviceId: 'ser-001',
        status: BookingStatus.serviceCompleted,
        paymentStatus: PaymentStatus.paid,
        bookingDate: DateTime.now().subtract(const Duration(days: 14)),
        serviceStartTime: DateTime.now().subtract(const Duration(days: 14, hours: 3)),
        serviceEndTime: DateTime.now().subtract(const Duration(days: 14, hours: 2)),
        feedbackStatus: 'submitted',
      ),
    ];
  }

  @override
  Future<Booking> getBookingDetails(String tenantId, String bookingId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return Booking(
      bookingId: bookingId,
      customerId: 'c-001',
      staffId: 's-001',
      serviceId: 'ser-001',
      status: BookingStatus.confirmed,
      paymentStatus: PaymentStatus.paid,
      bookingDate: DateTime.now(),
      serviceStartTime: DateTime.now().add(const Duration(hours: 1)),
      serviceEndTime: DateTime.now().add(const Duration(hours: 2)),
      feedbackStatus: 'none',
    );
  }

  @override
  Future<Booking> createBooking(String tenantId, Booking booking) async {
    // final response = await dio.post('/tenants/$tenantId/bookings', data: ...);
    return booking;
  }

  @override
  Future<Booking> updateBooking(String tenantId, Booking booking) async {
    // final response = await dio.put('/tenants/$tenantId/bookings/${booking.bookingId}', data: ...);
    return booking;
  }

  @override
  Future<void> cancelBooking(String tenantId, String bookingId) async {
    // await dio.delete('/tenants/$tenantId/bookings/$bookingId');
  }
}
