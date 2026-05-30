import 'package:dio/dio.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_member.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_attendance.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_availability.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_review.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_performance.dart';

abstract class StaffRemoteDataSource {
  Future<List<StaffMember>> getStaff(String tenantId);
  Future<StaffMember> addStaff(String tenantId, StaffMember staff);
  Future<StaffMember> updateStaff(String tenantId, StaffMember staff);
  Future<void> deleteStaff(String tenantId, String staffId);
  Future<void> markAttendance(String tenantId, StaffAttendance attendance);
  Future<List<StaffAttendance>> getAttendance(String tenantId, String staffId);
  Future<void> updateAvailability(String tenantId, StaffAvailability availability);
  Future<List<StaffAvailability>> getAvailability(String tenantId, String staffId);
  Future<StaffReviewSummary> getStaffReviews(String tenantId, String staffId);
  Future<StaffPerformanceMetrics> getStaffPerformance(String tenantId, String staffId);
}

class StaffRemoteDataSourceImpl implements StaffRemoteDataSource {
  final Dio dio;

  StaffRemoteDataSourceImpl(this.dio);

  @override
  Future<List<StaffMember>> getStaff(String tenantId) async {
    final response = await dio.get('/tenants/$tenantId/staff');
    return (response.data as List).map((json) => _mapJsonToStaff(json)).toList();
  }

  @override
  Future<StaffMember> addStaff(String tenantId, StaffMember staff) async {
    final response = await dio.post('/tenants/$tenantId/staff', data: _mapStaffToJson(staff));
    return _mapJsonToStaff(response.data);
  }

  @override
  Future<StaffMember> updateStaff(String tenantId, StaffMember staff) async {
    final response = await dio.patch('/tenants/$tenantId/staff/${staff.id}', data: _mapStaffToJson(staff));
    return _mapJsonToStaff(response.data);
  }

  @override
  Future<void> deleteStaff(String tenantId, String staffId) async {
    await dio.delete('/tenants/$tenantId/staff/$staffId');
  }

  @override
  Future<void> markAttendance(String tenantId, StaffAttendance attendance) async {
    await dio.post('/tenants/$tenantId/staff/${attendance.staffId}/attendance', data: {
      'check_in': attendance.checkIn.toIso8601String(),
      'check_out': attendance.checkOut?.toIso8601String(),
    });
  }

  @override
  Future<List<StaffAttendance>> getAttendance(String tenantId, String staffId) async {
    final response = await dio.get('/tenants/$tenantId/staff/$staffId/attendance');
    return (response.data as List).map((json) => StaffAttendance(
      id: json['id'],
      staffId: staffId,
      checkIn: DateTime.parse(json['check_in']),
      checkOut: json['check_out'] != null ? DateTime.parse(json['check_out']) : null,
    )).toList();
  }

  @override
  Future<void> updateAvailability(String tenantId, StaffAvailability availability) async {
    await dio.post('/tenants/$tenantId/staff/${availability.staffId}/availability', data: {
      'start_time': availability.startTime.toIso8601String(),
      'end_time': availability.endTime.toIso8601String(),
      'status': availability.status.name,
      'reason': availability.reason,
    });
  }

  @override
  Future<List<StaffAvailability>> getAvailability(String tenantId, String staffId) async {
    final response = await dio.get('/tenants/$tenantId/staff/$staffId/availability');
    return (response.data as List).map((json) => StaffAvailability(
      id: json['id'],
      staffId: staffId,
      startTime: DateTime.parse(json['start_time']),
      endTime: DateTime.parse(json['end_time']),
      status: AvailabilityStatus.values.byName(json['status']),
      reason: json['reason'],
    )).toList();
  }

  @override
  Future<StaffReviewSummary> getStaffReviews(String tenantId, String staffId) async {
    final response = await dio.get('/tenants/$tenantId/staff/$staffId/reviews');
    final data = response.data;
    return StaffReviewSummary(
      staffId: staffId,
      averageRating: (data['average_rating'] as num).toDouble(),
      totalReviews: data['total_reviews'],
      recentComments: (data['recent_comments'] as List).map((c) => StaffReviewComment(
        id: c['id'],
        customerName: c['customer_name'],
        rating: (c['rating'] as num).toDouble(),
        comment: c['comment'],
        date: DateTime.parse(c['date']),
      )).toList(),
    );
  }

  @override
  Future<StaffPerformanceMetrics> getStaffPerformance(String tenantId, String staffId) async {
    final response = await dio.get('/tenants/$tenantId/staff/$staffId/performance');
    final data = response.data;
    return StaffPerformanceMetrics(
      staffId: staffId,
      totalServices: data['total_services'],
      totalRevenue: (data['total_revenue'] as num).toDouble(),
      averageRating: (data['average_rating'] as num).toDouble(),
      noShows: data['no_shows'],
      completions: data['completions'],
    );
  }

  StaffMember _mapJsonToStaff(Map<String, dynamic> json) {
    return StaffMember(
      id: json['id'],
      name: json['name'],
      role: json['role'],
      phone: json['phone'],
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> _mapStaffToJson(StaffMember staff) {
    return {
      'name': staff.name,
      'role': staff.role,
      'phone': staff.phone,
      'is_active': staff.isActive,
    };
  }
}
