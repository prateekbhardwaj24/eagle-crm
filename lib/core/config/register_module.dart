import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:eagle_crm/core/config/app_config.dart';
import 'package:eagle_crm/core/network/interceptors/auth_interceptor.dart';
import 'package:eagle_crm/core/network/interceptors/logging_interceptor.dart';
import 'package:eagle_crm/core/network/interceptors/retry_interceptor.dart';
import 'package:eagle_crm/core/network/interceptors/refresh_token_interceptor.dart';

// Schemas
import 'package:eagle_crm/features/customer/data/models/customer_model.dart';
import 'package:eagle_crm/features/staff/data/models/staff_model.dart';
import 'package:eagle_crm/features/booking/data/models/appointment_model.dart';
import 'package:eagle_crm/features/tenant/data/models/tenant_model.dart';
import 'package:eagle_crm/features/sync/data/models/pending_operation_model.dart';

@module
abstract class RegisterModule {
  @lazySingleton
  AppConfig get appConfig => AppConfig.instance;

  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage(
        aOptions: AndroidOptions(encryptedSharedPreferences: true),
      );

  @lazySingleton
  Dio dio(
    AppConfig config,
    AuthInterceptor authInterceptor,
    LoggingInterceptor loggingInterceptor,
  ) {
    final dio = Dio();
    dio.options.baseUrl = config.baseUrl;
    dio.options.connectTimeout = const Duration(seconds: 15);
    dio.options.receiveTimeout = const Duration(seconds: 15);
    
    dio.interceptors.addAll([
      authInterceptor,
      loggingInterceptor,
      RetryInterceptor(dio: dio),
      RefreshTokenInterceptor(),
    ]);

    return dio;
  }

  @Named('authDio')
  @lazySingleton
  Dio authDio(AppConfig config, LoggingInterceptor loggingInterceptor) {
    final dio = Dio();
    dio.options.baseUrl = config.baseUrl;
    dio.interceptors.add(loggingInterceptor);
    return dio;
  }

  @lazySingleton
  Connectivity get connectivity => Connectivity();

  @preResolve
  @lazySingleton
  Future<Isar> get isar async {
    final dir = await getApplicationDocumentsDirectory();
    return Isar.open(
      [
        CustomerModelSchema,
        StaffMemberModelSchema,
        AppointmentModelSchema,
        TenantModelSchema,
        PendingOperationModelSchema,
      ],
      directory: dir.path,
    );
  }
}
