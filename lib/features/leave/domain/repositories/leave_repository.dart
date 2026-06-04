import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/leave/domain/entities/leave_request.dart';

abstract class LeaveRepository {
  Future<Either<Failure, List<LeaveRequest>>> getLeaveHistory(String tenantId, String staffId);
  Future<Either<Failure, void>> submitLeaveRequest(String tenantId, LeaveRequest request);
}
