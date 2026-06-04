import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_member.dart';
import 'package:eagle_crm/features/staff/domain/entities/attendance_entry.dart';
import 'package:eagle_crm/features/staff/domain/entities/leave_request.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_performance.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_review.dart';

abstract class StaffRepository {
  Future<Either<Failure, List<StaffMember>>> getStaff(String tenantId);
  Future<Either<Failure, StaffMember>> addStaff(String tenantId, StaffMember staff);
  Future<Either<Failure, StaffMember>> updateStaff(String tenantId, StaffMember staff);
  Future<Either<Failure, void>> deleteStaff(String tenantId, String staffId);

  // Attendance
  Future<Either<Failure, void>> markAttendance(String tenantId, AttendanceEntry attendance);
  Future<Either<Failure, List<AttendanceEntry>>> getAttendanceHistory(String tenantId, String staffId);

  // Leave
  Future<Either<Failure, void>> submitLeaveRequest(String tenantId, LeaveRequest leave);
  Future<Either<Failure, List<LeaveRequest>>> getLeaveRequests(String tenantId, String staffId);

  // Reviews & Performance
  Future<Either<Failure, StaffReviewSummary>> getStaffReviews(String tenantId, String staffId);
  Future<Either<Failure, StaffPerformanceMetrics>> getStaffPerformance(String tenantId, String staffId);
}
