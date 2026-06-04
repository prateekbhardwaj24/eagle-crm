import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eagle_crm/core/routes/app_router.dart';
import 'package:eagle_crm/core/config/injection.dart';
import 'package:eagle_crm/core/theme/tenant_theme.dart';
import 'package:eagle_crm/features/tenant/presentation/bloc/tenant_bloc.dart';
import 'package:eagle_crm/features/auth/presentation/bloc/auth_bloc.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final router = getIt<AppRouter>().router;

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<TenantBloc>()..add(LoadSavedTenant()),
        ),
        BlocProvider(
          create: (context) => getIt<AuthBloc>()..add(AuthCheckRequested()),
        ),
      ],
      child: BlocBuilder<TenantBloc, TenantState>(
        builder: (context, state) {
          return MaterialApp.router(
            title: state.selectedTenant?.name ?? 'Eagle CRM',
            debugShowCheckedModeBanner: false,
            routerConfig: router,
            theme: TenantTheme.createTheme(state.selectedTenant?.settings),
          );
        },
      ),
    );
  }
}
