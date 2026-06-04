import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eagle_crm/features/staff/presentation/bloc/staff_bloc.dart';
import 'package:eagle_crm/features/tenant/presentation/bloc/tenant_bloc.dart';
import 'package:eagle_crm/core/config/injection.dart';
import 'package:go_router/go_router.dart';

class StaffListPage extends StatelessWidget {
  const StaffListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, tenantState) {
        final tenantId = tenantState.selectedTenant?.id ?? 'default';

        return BlocProvider(
          create: (context) => getIt<StaffBloc>()..add(LoadStaffRequested(tenantId)),
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Staff Management'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.leaderboard),
                  onPressed: () {
                    // Show Rankings / Employee of Month logic
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Staff Rankings coming soon!')),
                    );
                  },
                ),
              ],
            ),
            body: BlocBuilder<StaffBloc, StaffState>(
              builder: (context, state) {
                if (state is StaffLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is StaffLoaded) {
                  if (state.staff.isEmpty) {
                    return const Center(child: Text('No staff members found.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.staff.length,
                    itemBuilder: (context, index) {
                      final member = state.staff[index];
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.withValues(alpha: 0.1),
                            child: Text(member.name[0].toUpperCase(), style: const TextStyle(color: Colors.blue)),
                          ),
                          title: Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(member.role),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            context.push('/staff/${member.id}', extra: member);
                          },
                        ),
                      );
                    },
                  );
                } else if (state is StaffFailure) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                return const SizedBox.shrink();
              },
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Add Staff form coming soon!')),
                );
              },
              child: const Icon(Icons.add),
            ),
          ),
        );
      },
    );
  }
}
