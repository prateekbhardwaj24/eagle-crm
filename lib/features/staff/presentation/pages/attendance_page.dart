import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eagle_crm/features/staff/domain/entities/attendance_entry.dart';
import 'package:eagle_crm/features/staff/presentation/bloc/attendance_bloc.dart';
import 'package:eagle_crm/features/tenant/presentation/bloc/tenant_bloc.dart';
import 'package:eagle_crm/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:eagle_crm/core/config/injection.dart';
import 'package:intl/intl.dart';

class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, tenantState) {
        final tenantId = tenantState.selectedTenant?.id ?? 'default';
        
        return BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            // In real app, get current staff member ID from user session
            final staffId = 'current_staff_id'; 

            return BlocProvider(
              create: (context) => getIt<AttendanceBloc>()
                ..add(LoadAttendanceHistoryRequested(tenantId, staffId)),
              child: Scaffold(
                appBar: AppBar(title: const Text('Attendance')),
                body: BlocConsumer<AttendanceBloc, AttendanceState>(
                  listener: (context, state) {
                    if (state is AttendanceOperationSuccess) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Success!')));
                      context.read<AttendanceBloc>().add(LoadAttendanceHistoryRequested(tenantId, staffId));
                    } else if (state is AttendanceFailure) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
                    }
                  },
                  builder: (context, state) {
                    return Column(
                      children: [
                        _buildClockInSection(context, tenantId, staffId, state is AttendanceLoading),
                        const Divider(),
                        Expanded(child: _buildHistorySection(state)),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildClockInSection(BuildContext context, String tenantId, String staffId, bool isLoading) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text('Salon Geofence Active', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 120,
            child: ElevatedButton(
              onPressed: isLoading ? null : () => context.read<AttendanceBloc>().add(CheckInRequested(tenantId, staffId)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: isLoading 
                ? const CircularProgressIndicator(color: Colors.white)
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.touch_app, size: 40),
                      SizedBox(height: 8),
                      Text('TAP TO CLOCK IN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection(AttendanceState state) {
    if (state is AttendanceHistoryLoaded) {
      if (state.history.isEmpty) {
        return const Center(child: Text('No attendance logs for this month.'));
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: state.history.length,
        itemBuilder: (context, index) {
          final entry = state.history[index];
          return Card(
            child: ListTile(
              leading: Icon(Icons.check_circle, color: entry.status == AttendanceStatus.onTime ? Colors.green : Colors.orange),
              title: Text(DateFormat('EEEE, MMM dd').format(entry.checkIn)),
              subtitle: Text('In: ${DateFormat('hh:mm a').format(entry.checkIn)}'),
              trailing: Text(entry.status.name.toUpperCase()),
            ),
          );
        },
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}
