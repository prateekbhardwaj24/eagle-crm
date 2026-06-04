import 'package:dio/dio.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_member.dart';
import 'package:eagle_crm/features/staff/domain/entities/attendance_entry.dart';
import 'package:eagle_crm/features/staff/domain/entities/leave_request.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_performance.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_review.dart';
import 'package:injectable/injectable.dart';

abstract class StaffRemoteDataSource {
  Future<List<StaffMember>> getStaff(String tenantId);
  Future<StaffMember> addStaff(String tenantId, StaffMember staff);
  Future<StaffMember> updateStaff(String tenantId, StaffMember staff);
  Future<void> deleteStaff(String tenantId, String staffId);
  
  // Attendance
  Future<void> markAttendance(String tenantId, AttendanceEntry attendance);
  Future<List<AttendanceEntry>> getAttendanceHistory(String tenantId, String staffId);
  
  // Leave
  Future<void> submitLeaveRequest(String tenantId, LeaveRequest leave);
  Future<List<LeaveRequest>> getLeaveRequests(String tenantId, String staffId);

  // Performance
  Future<StaffReviewSummary> getStaffReviews(String tenantId, String staffId);
  Future<StaffPerformanceMetrics> getStaffPerformance(String tenantId, String staffId);
}

@LazySingleton(as: StaffRemoteDataSource)
class StaffRemoteDataSourceImpl implements StaffRemoteDataSource {
  final Dio dio;

  StaffRemoteDataSourceImpl(this.dio);

  @override
  Future<List<StaffMember>> getStaff(String tenantId) async {
    try {
      final response = await dio.get('/tenants/$tenantId/staff');
      return (response.data as List).map((json) => _mapJsonToStaff(json)).toList();
    } catch (e) {
      // Fallback to mock data for development
      return [
        StaffMember(id: 's-001', name: 'Rahul Staff', role: 'Senior Stylist', phone: '9876543210'),
        StaffMember(id: 's-002', name: 'Priya Stylist', role: 'Junior Stylist', phone: '9876543211'),
      ];
    }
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
  Future<void> markAttendance(String tenantId, AttendanceEntry attendance) async {
    await dio.post('/tenants/$tenantId/staff/${attendance.staffId}/attendance', data: {
      'check_in': attendance.checkIn.toIso8601String(),
      'check_out': attendance.checkOut?.toIso8601String(),
      'status': attendance.status.name,
      'latitude': attendance.latitude,
      'longitude': attendance.longitude,
    });
  }

  @override
  Future<List<AttendanceEntry>> getAttendanceHistory(String tenantId, String staffId) async {
    final response = await dio.get('/tenants/$tenantId/staff/$staffId/attendance');
    return (response.data as List).map((json) => AttendanceEntry(
      id: json['id'],
      staffId: staffId,
      checkIn: DateTime.parse(json['check_in']),
      checkOut: json['check_out'] != null ? DateTime.parse(json['check_out']) : null,
      status: AttendanceStatus.values.byName(json['status']),
      latitude: json['latitude'],
      longitude: json['longitude'],
    )).toList();
  }

  @override
  Future<void> submitLeaveRequest(String tenantId, LeaveRequest leave) async {
    await dio.post('/tenants/$tenantId/staff/${leave.staffId}/leaves', data: {
      'start_date': leave.startDate.toIso8601String(),
      'end_date': leave.endDate.toIso8601String(),
      'type': leave.type.name,
      'reason': leave.reason,
      'status': leave.status.name,
    });
  }

  @override
  Future<List<LeaveRequest>> getLeaveRequests(String tenantId, String staffId) async {
    final response = await dio.get('/tenants/$tenantId/staff/$staffId/leaves');
    return (response.data as List).map((json) => LeaveRequest(
      id: json['id'],
      staffId: staffId,
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      type: LeaveType.values.byName(json['type']),
      status: LeaveStatus.values.byName(json['status']),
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
      attendanceRate: (data['attendance_rate'] as num?)?.toDouble() ?? 0.0,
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
