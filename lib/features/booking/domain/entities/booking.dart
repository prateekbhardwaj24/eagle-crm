import 'package:equatable/equatable.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking_status.dart';
import 'package:eagle_crm/features/booking/domain/entities/payment_status.dart';

class Booking extends Equatable {
  final String bookingId;
  final String customerId;
  final String staffId;
  final String serviceId;
  final String? packageId;
  final BookingStatus status;
  final PaymentStatus paymentStatus;
  final DateTime bookingDate;
  final DateTime serviceStartTime;
  final DateTime serviceEndTime;
  final String feedbackStatus; // e.g., 'none', 'requested', 'submitted'

  const Booking({
    required this.bookingId,
    required this.customerId,
    required this.staffId,
    required this.serviceId,
    this.packageId,
    required this.status,
    required this.paymentStatus,
    required this.bookingDate,
    required this.serviceStartTime,
    required this.serviceEndTime,
    required this.feedbackStatus,
  });

  @override
  List<Object?> get props => [
        bookingId,
        customerId,
        staffId,
        serviceId,
        packageId,
        status,
        paymentStatus,
        bookingDate,
        serviceStartTime,
        serviceEndTime,
        feedbackStatus,
      ];
}
