import 'package:isar/isar.dart';
import 'package:eagle_crm/features/appointments/data/models/appointment_model.dart';
import 'package:eagle_crm/features/appointments/domain/entities/appointment.dart';

abstract class AppointmentLocalDataSource {
  Future<void> cacheAppointments(String tenantId, List<Appointment> appointments);
  Future<List<Appointment>> getAppointments(String tenantId);
  Future<void> saveAppointment(String tenantId, Appointment appointment, {bool isSynced = true});
  Future<void> deleteAppointment(String appointmentId);
}

class AppointmentLocalDataSourceImpl implements AppointmentLocalDataSource {
  final Isar isar;

  AppointmentLocalDataSourceImpl(this.isar);

  @override
  Future<void> cacheAppointments(String tenantId, List<Appointment> appointments) async {
    await isar.writeTxn(() async {
      await isar.appointmentModels.filter().tenantIdEqualTo(tenantId).deleteAll();
      final models = appointments.map((a) => AppointmentModel.fromEntity(a, tenantId)).toList();
      await isar.appointmentModels.putAll(models);
    });
  }

  @override
  Future<List<Appointment>> getAppointments(String tenantId) async {
    final models = await isar.appointmentModels.filter().tenantIdEqualTo(tenantId).findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> saveAppointment(String tenantId, Appointment appointment, {bool isSynced = true}) async {
    await isar.writeTxn(() async {
      final model = AppointmentModel.fromEntity(appointment, tenantId)..isSynced = isSynced;
      await isar.appointmentModels.put(model);
    });
  }

  @override
  Future<void> deleteAppointment(String appointmentId) async {
    await isar.writeTxn(() async {
      await isar.appointmentModels.filter().remoteIdEqualTo(appointmentId).deleteFirst();
    });
  }
}
