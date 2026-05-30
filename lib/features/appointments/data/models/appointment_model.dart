import 'package:isar/isar.dart';
import 'package:eagle_crm/features/appointments/domain/entities/appointment.dart';

part 'appointment_model.g.dart';

@collection
class AppointmentModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String remoteId;

  late String customerId;
  late String staffId;
  late String serviceId;
  late DateTime startTime;
  late int durationMinutes;
  
  @enumerated
  late AppointmentStatus status;

  @Index()
  late String tenantId;

  bool isSynced = true;

  AppointmentModel();

  factory AppointmentModel.fromEntity(Appointment entity, String tenantId) {
    return AppointmentModel()
      ..remoteId = entity.id
      ..customerId = entity.customerId
      ..staffId = entity.staffId
      ..serviceId = entity.serviceId
      ..startTime = entity.startTime
      ..durationMinutes = entity.durationMinutes
      ..status = entity.status
      ..tenantId = tenantId;
  }

  Appointment toEntity() {
    return Appointment(
      id: remoteId,
      customerId: customerId,
      staffId: staffId,
      serviceId: serviceId,
      startTime: startTime,
      durationMinutes: durationMinutes,
      status: status,
    );
  }
}
