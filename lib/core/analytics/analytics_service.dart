import 'package:eagle_crm/core/firebase/firebase_service.dart';
import 'package:injectable/injectable.dart';

abstract class AnalyticsService {
  Future<void> logScreenView({
    required String screenName,
    String? previousScreen,
  });

  Future<void> logUserAction(
    String action, {
    Map<String, Object>? parameters,
  });

  Future<void> logComponentInteraction({
    required String widgetName,
    required String interactionType,
    Map<String, Object>? parameters,
  });

  Future<void> setUserId(String? userId);
  Future<void> setUserProperty(String name, String value);
}

@LazySingleton(as: AnalyticsService)
class AnalyticsServiceImpl implements AnalyticsService {
  final FirebaseService _firebaseService;

  AnalyticsServiceImpl(this._firebaseService);

  @override
  Future<void> logScreenView({
    required String screenName,
    String? previousScreen,
  }) async {
    await _firebaseService.setCurrentScreen(screenName);
    await _firebaseService.logEvent('screen_view_custom', parameters: {
      'current_screen': screenName,
      if (previousScreen != null) 'previous_screen': previousScreen,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> logUserAction(
    String action, {
    Map<String, Object>? parameters,
  }) async {
    final params = parameters ?? {};
    params['timestamp'] = DateTime.now().toIso8601String();
    await _firebaseService.logEvent('user_action_$action', parameters: params);
  }

  @override
  Future<void> logComponentInteraction({
    required String widgetName,
    required String interactionType,
    Map<String, Object>? parameters,
  }) async {
    final params = parameters ?? {};
    params['widget_name'] = widgetName;
    params['interaction_type'] = interactionType;
    params['timestamp'] = DateTime.now().toIso8601String();
    await _firebaseService.logEvent('component_interaction', parameters: params);
  }

  @override
  Future<void> setUserId(String? userId) async {
    // In FirebaseService we don't have setUserId yet, let's assume logEvent for now
    // or we could add it to FirebaseService.
    await _firebaseService.logEvent('set_user_id', parameters: {'user_id': userId ?? 'anonymous'});
  }

  @override
  Future<void> setUserProperty(String name, String value) async {
    await _firebaseService.logEvent('set_user_property', parameters: {name: value});
  }
}
