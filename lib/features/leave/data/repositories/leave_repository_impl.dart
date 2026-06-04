import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/leave/domain/entities/leave_request.dart';
import 'package:eagle_crm/features/leave/domain/repositories/leave_repository.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: LeaveRepository)
class LeaveRepositoryImpl implements LeaveRepository {
  @override
  Future<Either<Failure, List<LeaveRequest>>> getLeaveHistory(String tenantId, String staffId) async {
    // Mock history
    await Future.delayed(const Duration(milliseconds: 500));
    return Right([]);
  }

  @override
  Future<Either<Failure, void>> submitLeaveRequest(String tenantId, LeaveRequest request) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return const Right(null);
  }
}
