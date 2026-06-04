enum AppEnvironment { dev, qa, staging, prod }

class AppConfig {
  final String baseUrl;
  final String environmentName;
  final bool firebaseEnabled;
  final bool loggingEnabled;
  final AppEnvironment environment;

  AppConfig._({
    required this.baseUrl,
    required this.environmentName,
    required this.firebaseEnabled,
    required this.loggingEnabled,
    required this.environment,
  });

  static AppConfig? _instance;

  static AppConfig get instance {
    if (_instance == null) {
      throw Exception("AppConfig must be initialized with an environment.");
    }
    return _instance!;
  }

  static void init({required AppEnvironment environment}) {
    switch (environment) {
      case AppEnvironment.dev:
        _instance = AppConfig._(
          baseUrl: 'https://dev-api.eaglecrm.com',
          environmentName: 'Development',
          firebaseEnabled: true,
          loggingEnabled: true,
          environment: AppEnvironment.dev,
        );
        break;
      case AppEnvironment.qa:
        _instance = AppConfig._(
          baseUrl: 'https://qa-api.eaglecrm.com',
          environmentName: 'QA',
          firebaseEnabled: true,
          loggingEnabled: true,
          environment: AppEnvironment.qa,
        );
        break;
      case AppEnvironment.staging:
        _instance = AppConfig._(
          baseUrl: 'https://staging-api.eaglecrm.com',
          environmentName: 'Staging',
          firebaseEnabled: true,
          loggingEnabled: true,
          environment: AppEnvironment.staging,
        );
        break;
      case AppEnvironment.prod:
        _instance = AppConfig._(
          baseUrl: 'https://api.eaglecrm.com',
          environmentName: 'Production',
          firebaseEnabled: true,
          loggingEnabled: false,
          environment: AppEnvironment.prod,
        );
        break;
    }
  }
}
