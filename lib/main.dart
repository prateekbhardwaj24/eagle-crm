import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart' hide FirebaseService;
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eagle_crm/core/config/injection.dart';
import 'package:eagle_crm/core/config/app_config.dart';
import 'package:eagle_crm/app.dart';
import 'package:eagle_crm/core/utils/app_bloc_observer.dart';
import 'package:eagle_crm/core/firebase/firebase_service.dart';

void main() async {
  runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize Environment
    AppConfig.init(environment: AppEnvironment.dev);

    // Initialize Firebase
    if (AppConfig.instance.firebaseEnabled) {
      await Firebase.initializeApp();
    }

    // Initialize Dependency Injection
    await configureDependencies();

    // Initialize Firebase Services (Remote Config, FCM, etc.)
    final firebaseService = getIt<FirebaseService>();
    await firebaseService.initialize();

    // Setup Crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

    // Setup BLoC Observer for logging
    Bloc.observer = AppBlocObserver();

    runApp(const App());
  }, (error, stack) => FirebaseCrashlytics.instance.recordError(error, stack, fatal: true));
}
