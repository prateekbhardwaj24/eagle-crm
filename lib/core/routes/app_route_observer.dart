import 'package:flutter/material.dart';
import 'package:eagle_crm/core/analytics/analytics_service.dart';
import 'package:injectable/injectable.dart';

@injectable
class AppRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  final AnalyticsService _analyticsService;

  AppRouteObserver(this._analyticsService);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute) {
      _logScreenView(route, previousRoute);
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute is PageRoute) {
      _logScreenView(newRoute, oldRoute);
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute is PageRoute && route is PageRoute) {
      _logScreenView(previousRoute, route);
    }
  }

  void _logScreenView(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final screenName = route.settings.name;
    final previousScreenName = previousRoute?.settings.name;

    if (screenName != null) {
      _analyticsService.logScreenView(
        screenName: screenName,
        previousScreen: previousScreenName,
      );
    }
  }
}
