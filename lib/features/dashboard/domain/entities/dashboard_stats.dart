import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final int todayBookings;
  final int upcomingBookings;
  final double revenueToday;
  final double revenueWeek;
  final double revenueMonth;
  final int activeStaff;
  final int pendingFeedback;

  const DashboardStats({
    required this.todayBookings,
    required this.upcomingBookings,
    required this.revenueToday,
    required this.revenueWeek,
    required this.revenueMonth,
    required this.activeStaff,
    required this.pendingFeedback,
  });

  @override
  List<Object?> get props => [
        todayBookings,
        upcomingBookings,
        revenueToday,
        revenueWeek,
        revenueMonth,
        activeStaff,
        pendingFeedback,
      ];
}
