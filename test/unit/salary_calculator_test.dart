import 'package:flutter_test/flutter_test.dart';
import 'package:eagle_crm/core/utils/salary_calculator.dart';
import 'package:eagle_crm/features/staff/domain/entities/attendance_entry.dart';
import 'package:eagle_crm/features/staff/domain/entities/leave_request.dart';

void main() {
  group('SalaryCalculator', () {
    test('calculateDeductions - basic unpaid leave', () {
      final deductions = SalaryCalculator.calculateDeductions(
        baseSalary: 30000,
        attendance: [],
        leaves: [
          LeaveRequest(
            id: '1',
            staffId: 's1',
            startDate: DateTime.now(),
            endDate: DateTime.now(),
            type: LeaveType.unpaid,
            status: LeaveStatus.approved,
            reason: 'Vacation',
          ),
        ],
        workingDaysInMonth: 30,
      );

      expect(deductions, 1000.0); // 1 day daily rate
    });

    test('calculateDeductions - late penalty', () {
      final deductions = SalaryCalculator.calculateDeductions(
        baseSalary: 30000,
        attendance: [
          AttendanceEntry(id: '1', staffId: 's1', checkIn: DateTime.now(), status: AttendanceStatus.late),
          AttendanceEntry(id: '2', staffId: 's1', checkIn: DateTime.now(), status: AttendanceStatus.late),
          AttendanceEntry(id: '3', staffId: 's1', checkIn: DateTime.now(), status: AttendanceStatus.late),
        ],
        leaves: [],
        workingDaysInMonth: 30,
      );

      expect(deductions, 500.0); // 3 lates = 0.5 day deduction
    });
  });
}
