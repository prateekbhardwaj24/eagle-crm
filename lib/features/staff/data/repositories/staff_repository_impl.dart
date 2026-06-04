import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/network/network_info.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_member.dart';
import 'package:eagle_crm/features/staff/domain/entities/attendance_entry.dart';
import 'package:eagle_crm/features/staff/domain/entities/leave_request.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_performance.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_review.dart';
import 'package:eagle_crm/features/staff/domain/repositories/staff_repository.dart';
import 'package:eagle_crm/features/staff/data/datasources/staff_remote_data_source.dart';
import 'package:eagle_crm/features/staff/data/datasources/staff_local_data_source.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: StaffRepository)
class StaffRepositoryImpl implements StaffRepository {
  final StaffRemoteDataSource remoteDataSource;
  final StaffLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  StaffRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<StaffMember>>> getStaff(String tenantId) async {
    if (await networkInfo.isConnected) {
      try {
        final staff = await remoteDataSource.getStaff(tenantId);
        await localDataSource.cacheStaff(tenantId, staff);
        return Right(staff);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      final localStaff = await localDataSource.getStaff(tenantId);
      return Right(localStaff);
    }
  }

  @override
  Future<Either<Failure, StaffMember>> addStaff(String tenantId, StaffMember staff) async {
    if (await networkInfo.isConnected) {
      try {
        final newStaff = await remoteDataSource.addStaff(tenantId, staff);
        await localDataSource.saveStaffMember(tenantId, newStaff);
        return Right(newStaff);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, StaffMember>> updateStaff(String tenantId, StaffMember staff) async {
    if (await networkInfo.isConnected) {
      try {
        final updatedStaff = await remoteDataSource.updateStaff(tenantId, staff);
        await localDataSource.saveStaffMember(tenantId, updatedStaff);
        return Right(updatedStaff);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteStaff(String tenantId, String staffId) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteStaff(tenantId, staffId);
        await localDataSource.deleteStaffMember(staffId);
        return const Right(null);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> markAttendance(String tenantId, AttendanceEntry attendance) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.markAttendance(tenantId, attendance);
        return const Right(null);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, List<AttendanceEntry>>> getAttendanceHistory(String tenantId, String staffId) async {
    if (await networkInfo.isConnected) {
      try {
        final history = await remoteDataSource.getAttendanceHistory(tenantId, staffId);
        return Right(history);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, void>> submitLeaveRequest(String tenantId, LeaveRequest leave) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.submitLeaveRequest(tenantId, leave);
        return const Right(null);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, List<LeaveRequest>>> getLeaveRequests(String tenantId, String staffId) async {
    if (await networkInfo.isConnected) {
      try {
        final leaves = await remoteDataSource.getLeaveRequests(tenantId, staffId);
        return Right(leaves);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, StaffReviewSummary>> getStaffReviews(String tenantId, String staffId) async {
    if (await networkInfo.isConnected) {
      try {
        final reviews = await remoteDataSource.getStaffReviews(tenantId, staffId);
        return Right(reviews);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }

  @override
  Future<Either<Failure, StaffPerformanceMetrics>> getStaffPerformance(String tenantId, String staffId) async {
    if (await networkInfo.isConnected) {
      try {
        final performance = await remoteDataSource.getStaffPerformance(tenantId, staffId);
        return Right(performance);
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure());
    }
  }
}
