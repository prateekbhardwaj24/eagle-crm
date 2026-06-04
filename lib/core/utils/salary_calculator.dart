import 'package:eagle_crm/features/staff/domain/entities/attendance_entry.dart';
import 'package:eagle_crm/features/staff/domain/entities/leave_request.dart';

class SalaryCalculator {
  static double calculateDeductions({
    required double baseSalary,
    required List<AttendanceEntry> attendance,
    required List<LeaveRequest> leaves,
    required int workingDaysInMonth,
  }) {
    final dailyRate = baseSalary / workingDaysInMonth;
    
    // 1. Calculate Unpaid Absences
    // Simple logic: if day in month not in attendance and not in approved paid leave, it's LOP
    // Real implementation would iterate through calendar
    
    // For now, assume unapproved leave is LOP
    final unpaidLeaveDays = leaves.where((l) => l.type == LeaveType.unpaid && l.status == LeaveStatus.approved).length;
    final rejectedLeaveDays = leaves.where((l) => l.status == LeaveStatus.rejected).length;

    // 2. Late check-in penalties (e.g., 3 lates = 0.5 day deduction)
    final lateCount = attendance.where((a) => a.status == AttendanceStatus.late).length;
    final lateDeductionDays = (lateCount / 3).floor() * 0.5;

    return (unpaidLeaveDays + rejectedLeaveDays + lateDeductionDays) * dailyRate;
  }
}
