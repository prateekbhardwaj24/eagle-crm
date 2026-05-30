import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'package:eagle_crm/core/routing/app_router.dart';
import 'package:eagle_crm/core/firebase/firebase_service.dart';
import 'package:eagle_crm/core/platform/network_info.dart';
import 'package:eagle_crm/core/network/api_client.dart';

// Sync
import 'package:eagle_crm/features/sync/domain/repositories/sync_repository.dart';
import 'package:eagle_crm/features/sync/data/repositories/sync_repository_impl.dart';
import 'package:eagle_crm/features/sync/presentation/viewmodels/sync_manager.dart';

// Auth
import 'package:eagle_crm/features/auth/domain/repositories/auth_repository.dart';
import 'package:eagle_crm/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:eagle_crm/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:eagle_crm/features/auth/presentation/viewmodels/auth_bloc.dart';

// Tenant
import 'package:eagle_crm/features/tenant/domain/repositories/tenant_repository.dart';
import 'package:eagle_crm/features/tenant/data/repositories/tenant_repository_impl.dart';
import 'package:eagle_crm/features/tenant/data/datasources/tenant_remote_data_source.dart';
import 'package:eagle_crm/features/tenant/data/datasources/tenant_local_data_source.dart';
import 'package:eagle_crm/features/tenant/presentation/viewmodels/tenant_bloc.dart';

// Customer
import 'package:eagle_crm/features/customer/domain/repositories/customer_repository.dart';
import 'package:eagle_crm/features/customer/data/repositories/customer_repository_impl.dart';
import 'package:eagle_crm/features/customer/data/datasources/customer_remote_data_source.dart';
import 'package:eagle_crm/features/customer/data/datasources/customer_local_data_source.dart';
import 'package:eagle_crm/features/customer/presentation/viewmodels/customer_bloc.dart';

// Staff
import 'package:eagle_crm/features/staff/domain/repositories/staff_repository.dart';
import 'package:eagle_crm/features/staff/data/repositories/staff_repository_impl.dart';
import 'package:eagle_crm/features/staff/data/datasources/staff_remote_data_source.dart';
import 'package:eagle_crm/features/staff/data/datasources/staff_local_data_source.dart';

// Appointments
import 'package:eagle_crm/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:eagle_crm/features/appointments/data/repositories/appointment_repository_impl.dart';
import 'package:eagle_crm/features/appointments/data/datasources/appointment_remote_data_source.dart';
import 'package:eagle_crm/features/appointments/data/datasources/appointment_local_data_source.dart';

// Models for Isar
import 'package:eagle_crm/features/customer/data/models/customer_model.dart';
import 'package:eagle_crm/features/staff/data/models/staff_model.dart';
import 'package:eagle_crm/features/appointments/data/models/appointment_model.dart';
import 'package:eagle_crm/features/tenant/data/models/tenant_model.dart';
import 'package:eagle_crm/features/sync/data/models/pending_operation_model.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Core
  final dio = Dio();
  getIt.registerLazySingleton(() => dio);
  getIt.registerLazySingleton(() => ApiClient(getIt<Dio>()));
  getIt.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(Connectivity()));
  getIt.registerLazySingleton(() => AppRouter());
  getIt.registerLazySingleton(() => FirebaseService());

  // Isar
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [
      CustomerModelSchema,
      StaffMemberModelSchema,
      AppointmentModelSchema,
      TenantModelSchema,
      PendingOperationModelSchema,
    ],
    directory: dir.path,
  );
  getIt.registerLazySingleton(() => isar);

  // Sync
  getIt.registerLazySingleton<SyncRepository>(
    () => SyncRepositoryImpl(isar: getIt<Isar>(), dio: getIt<Dio>()),
  );
  getIt.registerLazySingleton(
    () => SyncManager(syncRepository: getIt<SyncRepository>(), connectivity: Connectivity()),
  );

  // Data Sources
  getIt.registerLazySingleton<AuthRemoteDataSource>(() => AuthRemoteDataSourceImpl(getIt<Dio>()));
  
  getIt.registerLazySingleton<TenantRemoteDataSource>(() => TenantRemoteDataSourceImpl(getIt<Dio>()));
  getIt.registerLazySingleton<TenantLocalDataSource>(() => TenantLocalDataSourceImpl(getIt<Isar>()));
  
  getIt.registerLazySingleton<CustomerRemoteDataSource>(() => CustomerRemoteDataSourceImpl(getIt<Dio>()));
  getIt.registerLazySingleton<CustomerLocalDataSource>(() => CustomerLocalDataSourceImpl(getIt<Isar>()));
  
  getIt.registerLazySingleton<StaffRemoteDataSource>(() => StaffRemoteDataSourceImpl(getIt<Dio>()));
  getIt.registerLazySingleton<StaffLocalDataSource>(() => StaffLocalDataSourceImpl(getIt<Isar>()));
  
  getIt.registerLazySingleton<AppointmentRemoteDataSource>(() => AppointmentRemoteDataSourceImpl(getIt<Dio>()));
  getIt.registerLazySingleton<AppointmentLocalDataSource>(() => AppointmentLocalDataSourceImpl(getIt<Isar>()));

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: getIt<AuthRemoteDataSource>(), networkInfo: getIt<NetworkInfo>()),
  );
  getIt.registerLazySingleton<TenantRepository>(
    () => TenantRepositoryImpl(
      remoteDataSource: getIt<TenantRemoteDataSource>(),
      localDataSource: getIt<TenantLocalDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<CustomerRepository>(
    () => CustomerRepositoryImpl(
      remoteDataSource: getIt<CustomerRemoteDataSource>(),
      localDataSource: getIt<CustomerLocalDataSource>(),
      syncRepository: getIt<SyncRepository>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<StaffRepository>(
    () => StaffRepositoryImpl(
      remoteDataSource: getIt<StaffRemoteDataSource>(),
      localDataSource: getIt<StaffLocalDataSource>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );
  getIt.registerLazySingleton<AppointmentRepository>(
    () => AppointmentRepositoryImpl(
      remoteDataSource: getIt<AppointmentRemoteDataSource>(),
      localDataSource: getIt<AppointmentLocalDataSource>(),
      syncRepository: getIt<SyncRepository>(),
      networkInfo: getIt<NetworkInfo>(),
    ),
  );

  // BLoCs
  getIt.registerFactory(() => AuthBloc(authRepository: getIt<AuthRepository>(), firebaseService: getIt<FirebaseService>()));
  getIt.registerFactory(() => TenantBloc(repository: getIt<TenantRepository>()));
  getIt.registerFactory(() => CustomerBloc(repository: getIt<CustomerRepository>()));
}
