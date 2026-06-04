import 'package:equatable/equatable.dart';

class StaffPerformanceMetrics extends Equatable {
  final String staffId;
  final int totalServices;
  final double totalRevenue;
  final double averageRating;
  final int noShows;
  final int completions;
  final double attendanceRate;

  const StaffPerformanceMetrics({
    required this.staffId,
    required this.totalServices,
    required this.totalRevenue,
    required this.averageRating,
    required this.noShows,
    required this.completions,
    required this.attendanceRate,
  });

  @override
  List<Object?> get props => [
        staffId,
        totalServices,
        totalRevenue,
        averageRating,
        noShows,
        completions,
        attendanceRate,
      ];
}
