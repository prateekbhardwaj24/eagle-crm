import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eagle_crm/features/leave/presentation/bloc/leave_bloc.dart';
import 'package:eagle_crm/features/tenant/presentation/bloc/tenant_bloc.dart';
import 'package:eagle_crm/core/config/injection.dart';
import 'package:intl/intl.dart';

class LeavePage extends StatelessWidget {
  const LeavePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, tenantState) {
        final tenantId = tenantState.selectedTenant?.id ?? 'default';
        const staffId = 'current_user';

        return BlocProvider(
          create: (context) => getIt<LeaveBloc>()..add(LoadLeaveHistory(tenantId, staffId)),
          child: Scaffold(
            appBar: AppBar(title: const Text('Leave Management')),
            body: BlocBuilder<LeaveBloc, LeaveState>(
              builder: (context, state) {
                if (state is LeaveLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is LeaveHistoryLoaded) {
                  if (state.history.isEmpty) {
                    return const Center(child: Text('No leave history found.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.history.length,
                    itemBuilder: (context, index) {
                      final request = state.history[index];
                      return Card(
                        child: ListTile(
                          title: Text(request.type.name.toUpperCase()),
                          subtitle: Text('${DateFormat('MMM dd').format(request.startDate)} - ${DateFormat('MMM dd').format(request.endDate)}'),
                          trailing: Text(request.status.name.toUpperCase()),
                        ),
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () => _showLeaveRequestDialog(context, tenantId, staffId),
              child: const Icon(Icons.add),
            ),
          ),
        );
      },
    );
  }

  void _showLeaveRequestDialog(BuildContext context, String tenantId, String staffId) {
    // Basic dialog to simulate leave request
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apply for Leave'),
        content: const Text('Do you want to apply for a 1-day Sick Leave for today?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              // Submit logic
              Navigator.pop(context);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }
}
