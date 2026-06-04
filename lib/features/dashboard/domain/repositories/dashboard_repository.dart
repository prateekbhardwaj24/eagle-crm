import 'package:dartz/dartz.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/features/dashboard/domain/entities/dashboard_stats.dart';

abstract class DashboardRepository {
  Future<Either<Failure, DashboardStats>> getDashboardStats(String tenantId);
}
