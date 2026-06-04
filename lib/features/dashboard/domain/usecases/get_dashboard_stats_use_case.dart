import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/usecases/usecase.dart';
import 'package:eagle_crm/features/dashboard/domain/entities/dashboard_stats.dart';
import 'package:eagle_crm/features/dashboard/domain/repositories/dashboard_repository.dart';

@injectable
class GetDashboardStatsUseCase implements UseCase<DashboardStats, String> {
  final DashboardRepository repository;

  GetDashboardStatsUseCase(this.repository);

  @override
  Future<Either<Failure, DashboardStats>> call(String tenantId) async {
    return await repository.getDashboardStats(tenantId);
  }
}
