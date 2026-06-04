import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eagle_crm/features/staff/domain/entities/staff_member.dart';
import 'package:eagle_crm/features/staff/presentation/bloc/staff_bloc.dart';
import 'package:eagle_crm/features/tenant/presentation/bloc/tenant_bloc.dart';
import 'package:eagle_crm/core/config/injection.dart';

class StaffProfilePage extends StatefulWidget {
  final String? staffId;
  final StaffMember? staff;

  const StaffProfilePage({super.key, this.staffId, this.staff});

  @override
  State<StaffProfilePage> createState() => _StaffProfilePageState();
}

class _StaffProfilePageState extends State<StaffProfilePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, tenantState) {
        final tenantId = tenantState.selectedTenant?.id ?? 'default';
        final id = widget.staff?.id ?? widget.staffId;

        return BlocProvider(
          create: (context) {
            final bloc = getIt<StaffBloc>();
            if (id != null) {
              bloc.add(LoadStaffPerformanceRequested(tenantId, id));
            }
            return bloc;
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Staff Profile'),
              bottom: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Details'),
                  Tab(text: 'Performance'),
                ],
              ),
            ),
            body: widget.staff == null && widget.staffId == null 
              ? const Center(child: Text('Staff not found'))
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildDetailsTab(widget.staff ?? StaffMember(id: id!, name: 'Loading...', role: '', phone: '')),
                    _buildPerformanceTab(),
                  ],
                ),
          ),
        );
      },
    );
  }

  Widget _buildDetailsTab(StaffMember staff) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: CircleAvatar(
            radius: 50,
            backgroundColor: Colors.blue.withValues(alpha: 0.1),
            child: Text(
              staff.name.isNotEmpty ? staff.name[0].toUpperCase() : '?',
              style: const TextStyle(fontSize: 40, color: Colors.blue, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildInfoCard([
          _buildInfoRow(Icons.person, 'Full Name', staff.name),
          _buildInfoRow(Icons.badge, 'Role', staff.role),
          _buildInfoRow(Icons.phone, 'Phone', staff.phone),
          _buildInfoRow(Icons.check_circle, 'Status', staff.isActive ? 'Active' : 'Inactive'),
        ]),
      ],
    );
  }

  Widget _buildPerformanceTab() {
    return BlocBuilder<StaffBloc, StaffState>(
      builder: (context, state) {
        if (state is StaffLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is StaffPerformanceLoaded) {
          final stats = state.performance;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Monthly Performance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildStatGrid(stats),
            ],
          );
        } else if (state is StaffFailure) {
          return Center(child: Text('Error: ${state.message}'));
        }
        return const Center(child: Text('No performance data available.'));
      },
    );
  }

  Widget _buildStatGrid(dynamic stats) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        _buildStatCard('Revenue', '₹${stats.totalRevenue.toInt()}', Icons.payments, Colors.green),
        _buildStatCard('Avg Rating', stats.averageRating.toStringAsFixed(1), Icons.star, Colors.orange),
        _buildStatCard('Services', stats.totalServices.toString(), Icons.content_cut, Colors.blue),
        _buildStatCard('Attendance', '${stats.attendanceRate.toInt()}%', Icons.event_available, Colors.purple),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
