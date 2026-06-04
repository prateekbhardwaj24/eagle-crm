import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eagle_crm/features/promotions/presentation/bloc/promotions_bloc.dart';
import 'package:eagle_crm/features/tenant/presentation/bloc/tenant_bloc.dart';
import 'package:eagle_crm/core/config/injection.dart';

class OffersPage extends StatelessWidget {
  const OffersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TenantBloc, TenantState>(
      builder: (context, tenantState) {
        final tenantId = tenantState.selectedTenant?.id ?? 'default';

        return BlocProvider(
          create: (context) => getIt<PromotionsBloc>()..add(LoadOffers(tenantId)),
          child: Scaffold(
            appBar: AppBar(title: const Text('Offers & Promotions')),
            body: BlocBuilder<PromotionsBloc, PromotionsState>(
              builder: (context, state) {
                if (state is PromotionsLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is OffersLoaded) {
                  if (state.offers.isEmpty) {
                    return const Center(child: Text('No active offers found.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.offers.length,
                    itemBuilder: (context, index) {
                      final offer = state.offers[index];
                      return Card(
                        child: ListTile(
                          title: Text(offer.code),
                          subtitle: Text('${offer.type.name}: ${offer.value}'),
                        ),
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        );
      },
    );
  }
}
