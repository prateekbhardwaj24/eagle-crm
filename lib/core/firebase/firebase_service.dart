import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class FirebaseService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;
  final FirebasePerformance _performance = FirebasePerformance.instance;
  final Logger _logger = Logger();

  Future<void> initialize() async {
    try {
      // 1. Remote Config Setup
      await _remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(minutes: 1),
        minimumFetchInterval: kDebugMode ? Duration.zero : const Duration(hours: 12),
      ));
      await _remoteConfig.setDefaults({
        'enable_product_recommendations': true,
        'enable_experimental_dashboard': false,
        'sync_interval_seconds': 300,
      });
      await _remoteConfig.fetchAndActivate();

      // 2. FCM Setup
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        String? token = await _messaging.getToken();
        _logger.i('FCM Token: $token');
      }

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _logger.i('Received foreground message: ${message.notification?.title}');
        // TODO: Show local notification
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _logger.i('App opened via notification: ${message.data}');
        // TODO: Navigate to specific screen based on data
      });

      // 3. Crashlytics Setup
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(!kDebugMode);

      // 4. Performance Monitoring
      await _performance.setPerformanceCollectionEnabled(!kDebugMode);

    } catch (e, stack) {
      _logger.e('Error initializing Firebase services: $e');
      FirebaseCrashlytics.instance.recordError(e, stack);
    }
  }

  // Remote Config Getters
  bool get enableProductRecommendations => _remoteConfig.getBool('enable_product_recommendations');
  bool get enableExperimentalDashboard => _remoteConfig.getBool('enable_experimental_dashboard');

  // Analytics Helpers
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    await _analytics.logEvent(name: name, parameters: parameters);
  }

  Future<void> logCheckoutSuccess(String method, double amount) async {
    await _analytics.logEvent(name: 'checkout_success', parameters: {
      'payment_method': method,
      'value': amount,
      'currency': 'INR',
    });
  }

  Future<void> logStaffAction(String action, String staffId) async {
    await _analytics.logEvent(name: 'staff_action', parameters: {
      'action': action,
      'staff_id': staffId,
    });
  }

  Future<void> logLogin(String method) async {
    await _analytics.logLogin(loginMethod: method);
  }

  Future<void> setCurrentScreen(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  // Crashlytics Helpers
  Future<void> recordError(dynamic error, StackTrace? stack, {bool fatal = false}) async {
    await FirebaseCrashlytics.instance.recordError(error, stack, fatal: fatal);
  }

  // Performance Helpers
  Future<Trace> startTrace(String name) async {
    final trace = _performance.newTrace(name);
    await trace.start();
    return trace;
  }

  Future<void> stopTrace(Trace trace) async {
    await trace.stop();
  }
}
