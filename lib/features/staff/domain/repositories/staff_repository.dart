import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import '../entities/staff_member.dart';
import '../entities/staff_attendance.dart';
import '../entities/staff_availability.dart';
import '../entities/staff_review.dart';
import '../entities/staff_performance.dart';

abstract class StaffRepository {
  Future<Either<Failure, List<StaffMember>>> getStaff(String tenantId);
  Future<Either<Failure, StaffMember>> addStaff(String tenantId, StaffMember staff);
  Future<Either<Failure, StaffMember>> updateStaff(String tenantId, StaffMember staff);
  Future<Either<Failure, void>> deleteStaff(String tenantId, String staffId);

  // Attendance
  Future<Either<Failure, void>> markAttendance(String tenantId, StaffAttendance attendance);
  Future<Either<Failure, List<StaffAttendance>>> getAttendance(String tenantId, String staffId);

  // Availability/Leave
  Future<Either<Failure, void>> updateAvailability(String tenantId, StaffAvailability availability);
  Future<Either<Failure, List<StaffAvailability>>> getAvailability(String tenantId, String staffId);

  // Reviews & Performance
  Future<Either<Failure, StaffReviewSummary>> getStaffReviews(String tenantId, String staffId);
  Future<Either<Failure, StaffPerformanceMetrics>> getStaffPerformance(String tenantId, String staffId);
}
