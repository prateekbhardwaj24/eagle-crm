import 'package:isar/isar.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking_status.dart';
import 'package:eagle_crm/features/booking/domain/entities/payment_status.dart';

part 'booking_model.g.dart';

@collection
class BookingModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String remoteId;

  late String tenantId;
  late String customerId;
  late String staffId;
  late String serviceId;
  String? packageId;

  @enumerated
  late BookingStatus status;

  @enumerated
  late PaymentStatus paymentStatus;

  late DateTime bookingDate;
  late DateTime serviceStartTime;
  late DateTime serviceEndTime;
  late String feedbackStatus;
  
  bool isSynced = true;

  Booking toEntity() {
    return Booking(
      bookingId: remoteId,
      customerId: customerId,
      staffId: staffId,
      serviceId: serviceId,
      packageId: packageId,
      status: status,
      paymentStatus: paymentStatus,
      bookingDate: bookingDate,
      serviceStartTime: serviceStartTime,
      serviceEndTime: serviceEndTime,
      feedbackStatus: feedbackStatus,
    );
  }

  static BookingModel fromEntity(Booking entity, String tenantId) {
    return BookingModel()
      ..remoteId = entity.bookingId
      ..tenantId = tenantId
      ..customerId = entity.customerId
      ..staffId = entity.staffId
      ..serviceId = entity.serviceId
      ..packageId = entity.packageId
      ..status = entity.status
      ..paymentStatus = entity.paymentStatus
      ..bookingDate = entity.bookingDate
      ..serviceStartTime = entity.serviceStartTime
      ..serviceEndTime = entity.serviceEndTime
      ..feedbackStatus = entity.feedbackStatus;
  }
}
