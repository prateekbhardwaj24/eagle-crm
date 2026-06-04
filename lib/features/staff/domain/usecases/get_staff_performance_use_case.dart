import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_performance.dart';
import 'package:eagle_crm/features/staff/domain/repositories/staff_repository.dart';
import 'package:injectable/injectable.dart';

@injectable
class GetStaffPerformanceUseCase implements UseCase<StaffPerformanceMetrics, GetStaffPerformanceParams> {
  final StaffRepository repository;

  GetStaffPerformanceUseCase(this.repository);

  @override
  Future<Either<Failure, StaffPerformanceMetrics>> call(GetStaffPerformanceParams params) async {
    return await repository.getStaffPerformance(params.tenantId, params.staffId);
  }
}

class GetStaffPerformanceParams extends Equatable {
  final String tenantId;
  final String staffId;

  const GetStaffPerformanceParams({required this.tenantId, required this.staffId});

  @override
  List<Object?> get props => [tenantId, staffId];
}
