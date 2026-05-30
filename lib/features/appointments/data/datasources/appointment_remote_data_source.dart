import 'package:dio/dio.dart';
import 'package:eagle_crm/features/appointments/domain/entities/appointment.dart';

abstract class AppointmentRemoteDataSource {
  Future<List<Appointment>> getAppointments(String tenantId, {DateTime? from, DateTime? to});
  Future<Appointment> createAppointment(String tenantId, Appointment appointment);
  Future<Appointment> updateAppointment(String tenantId, Appointment appointment);
  Future<void> cancelAppointment(String tenantId, String appointmentId);
}

class AppointmentRemoteDataSourceImpl implements AppointmentRemoteDataSource {
  final Dio dio;

  AppointmentRemoteDataSourceImpl(this.dio);

  @override
  Future<List<Appointment>> getAppointments(String tenantId, {DateTime? from, DateTime? to}) async {
    final response = await dio.get('/tenants/$tenantId/appointments', queryParameters: {
      'from': from?.toIso8601String(),
      'to': to?.toIso8601String(),
    });
    return (response.data as List).map((json) => _mapJsonToAppointment(json)).toList();
  }

  @override
  Future<Appointment> createAppointment(String tenantId, Appointment appointment) async {
    final response = await dio.post('/tenants/$tenantId/appointments', data: _mapAppointmentToJson(appointment));
    return _mapJsonToAppointment(response.data);
  }

  @override
  Future<Appointment> updateAppointment(String tenantId, Appointment appointment) async {
    final response = await dio.patch('/tenants/$tenantId/appointments/${appointment.id}', data: _mapAppointmentToJson(appointment));
    return _mapJsonToAppointment(response.data);
  }

  @override
  Future<void> cancelAppointment(String tenantId, String appointmentId) async {
    await dio.delete('/tenants/$tenantId/appointments/$appointmentId');
  }

  Appointment _mapJsonToAppointment(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      customerId: json['customer_id'],
      staffId: json['staff_id'],
      serviceId: json['service_id'],
      startTime: DateTime.parse(json['start_time']),
      durationMinutes: json['duration_minutes'],
      status: AppointmentStatus.values.byName(json['status']),
    );
  }

  Map<String, dynamic> _mapAppointmentToJson(Appointment appointment) {
    return {
      'customer_id': appointment.customerId,
      'staff_id': appointment.staffId,
      'service_id': appointment.serviceId,
      'start_time': appointment.startTime.toIso8601String(),
      'duration_minutes': appointment.durationMinutes,
      'status': appointment.status.name,
    };
  }
}
