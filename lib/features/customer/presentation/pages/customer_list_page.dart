import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eagle_crm/features/customer/presentation/bloc/customer_bloc.dart';
import 'package:eagle_crm/features/tenant/presentation/bloc/tenant_bloc.dart';
import 'package:eagle_crm/core/config/injection.dart';
import 'package:go_router/go_router.dart';

class CustomerListPage extends StatefulWidget {
  const CustomerListPage({super.key});

  @override
  State<CustomerListPage> createState() => _CustomerListPageState();
}

class _CustomerListPageState extends State<CustomerListPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, tenantState) {
        final tenantId = tenantState.selectedTenant?.id ?? 'default';

        return BlocProvider(
          create: (context) => getIt<CustomerBloc>()..add(LoadCustomers(tenantId)),
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Customers'),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(60),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by name or phone...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                    ),
                    onChanged: (query) {
                      context.read<CustomerBloc>().add(SearchCustomers(tenantId, query));
                    },
                  ),
                ),
              ),
            ),
            body: BlocBuilder<CustomerBloc, CustomerState>(
              builder: (context, state) {
                if (state is CustomerLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is CustomersLoaded) {
                  if (state.customers.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_off, size: 64, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            'No customers found',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                          ),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<CustomerBloc>().add(LoadCustomers(tenantId));
                    },
                    child: ListView.builder(
                      itemCount: state.customers.length,
                      padding: const EdgeInsets.all(16),
                      itemBuilder: (context, index) {
                        final customer = state.customers[index];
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
                              child: Text(
                                customer.name[0].toUpperCase(),
                                style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(customer.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(customer.phone),
                            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                            onTap: () {
                              context.push('/customers/${customer.id}', extra: customer);
                            },
                          ),
                        );
                      },
                    ),
                  );
                } else if (state is CustomerFailure) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Error: ${state.message}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            context.read<CustomerBloc>().add(LoadCustomers(tenantId));
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                // Show Add Customer Dialog/Page
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Add Customer form coming soon!')),
                );
              },
              child: const Icon(Icons.add),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
