import 'package:isar/isar.dart';
import 'package:eagle_crm/features/booking/data/models/booking_model.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:injectable/injectable.dart';

abstract class BookingLocalDataSource {
  Future<void> cacheBookings(String tenantId, List<Booking> bookings);
  Future<List<Booking>> getBookings(String tenantId);
  Future<void> saveBooking(String tenantId, Booking booking, {bool isSynced = true});
  Future<void> deleteBooking(String bookingId);
}

@LazySingleton(as: BookingLocalDataSource)
class BookingLocalDataSourceImpl implements BookingLocalDataSource {
  final Isar isar;

  BookingLocalDataSourceImpl(this.isar);

  @override
  Future<void> cacheBookings(String tenantId, List<Booking> bookings) async {
    await isar.writeTxn(() async {
      await isar.bookingModels.filter().tenantIdEqualTo(tenantId).deleteAll();
      final models = bookings.map((b) => BookingModel.fromEntity(b, tenantId)).toList();
      await isar.bookingModels.putAll(models);
    });
  }

  @override
  Future<List<Booking>> getBookings(String tenantId) async {
    final models = await isar.bookingModels.filter().tenantIdEqualTo(tenantId).findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> saveBooking(String tenantId, Booking booking, {bool isSynced = true}) async {
    await isar.writeTxn(() async {
      final model = BookingModel.fromEntity(booking, tenantId)..isSynced = isSynced;
      await isar.bookingModels.put(model);
    });
  }

  @override
  Future<void> deleteBooking(String bookingId) async {
    await isar.writeTxn(() async {
      await isar.bookingModels.filter().remoteIdEqualTo(bookingId).deleteFirst();
    });
  }
}
