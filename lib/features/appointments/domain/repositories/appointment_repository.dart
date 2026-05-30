import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import '../entities/appointment.dart';

abstract class AppointmentRepository {
  Future<Either<Failure, List<Appointment>>> getAppointments(String tenantId, {DateTime? from, DateTime? to});
  Future<Either<Failure, Appointment>> createAppointment(String tenantId, Appointment appointment);
  Future<Either<Failure, Appointment>> updateAppointment(String tenantId, Appointment appointment);
  Future<Either<Failure, void>> cancelAppointment(String tenantId, String appointmentId);
}
