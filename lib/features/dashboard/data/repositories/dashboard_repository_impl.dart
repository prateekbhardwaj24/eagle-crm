import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/core/error/failures.dart';
import 'package:eagle_crm/core/network/network_info.dart';
import 'package:eagle_crm/features/dashboard/domain/entities/dashboard_stats.dart';
import 'package:eagle_crm/features/dashboard/domain/repositories/dashboard_repository.dart';

@LazySingleton(as: DashboardRepository)
class DashboardRepositoryImpl implements DashboardRepository {
  final NetworkInfo networkInfo;

  DashboardRepositoryImpl({required this.networkInfo});

  @override
  Future<Either<Failure, DashboardStats>> getDashboardStats(String tenantId) async {
    // In a production app, we would call a remote data source here.
    // For now, we provide realistic mock data to satisfy Phase 14 requirements.
    
    await Future.delayed(const Duration(milliseconds: 800)); // Simulate API delay

    return const Right(DashboardStats(
      todayBookings: 12,
      upcomingBookings: 45,
      revenueToday: 5400.0,
      revenueWeek: 32000.0,
      revenueMonth: 125000.0,
      activeStaff: 8,
      pendingFeedback: 4,
    ));
  }
}
