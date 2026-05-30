import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eagle_crm/features/tenant/presentation/viewmodels/tenant_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, state) {
        final tenant = state.selectedTenant;
        
        return Scaffold(
          appBar: AppBar(
            title: Text(tenant?.name ?? 'Dashboard'),
            actions: [
              if (tenant?.logoUrl != null)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundImage: CachedNetworkImageProvider(tenant!.logoUrl),
                  ),
                ),
            ],
          ),
          drawer: Drawer(
            child: ListView(
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                  ),
                  child: const Text(
                    'Eagle CRM',
                    style: TextStyle(color: Colors.white, fontSize: 24),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.people),
                  title: const Text('Customers'),
                  onTap: () {
                    // Navigate to customer list
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.badge),
                  title: const Text('Staff'),
                  onTap: () {
                    // Navigate to staff list
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Appointments'),
                  onTap: () {
                    // Navigate to appointments
                  },
                ),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Today\'s Overview',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildStatCard('Appointments', '12', Colors.blue),
                    const SizedBox(width: 16),
                    _buildStatCard('Revenue', '₹5,400', Colors.green),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _buildStatCard('New Customers', '4', Colors.orange),
                    const SizedBox(width: 16),
                    _buildStatCard('No-Shows', '1', Colors.red),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Recent Activity',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: const Text('Rahul Sharma'),
                    subtitle: const Text('Haircut • 10:30 AM'),
                    trailing: const Chip(
                      label: Text('Completed'),
                      backgroundColor: Colors.greenAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              // Open quick appointment creator
            },
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
