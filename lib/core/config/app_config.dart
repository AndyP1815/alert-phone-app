import 'package:flutter/foundation.dart';

enum AppEnvironment { development, staging, production }

class AppConfig {
  AppConfig._();

  static const String _appEnvironment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String _baseUrlOverride = String.fromEnvironment('API_BASE_URL');

  static AppEnvironment get environment {
    return switch (_appEnvironment.toLowerCase()) {
      'production' || 'prod' => AppEnvironment.production,
      'staging' || 'stage' => AppEnvironment.staging,
      _ => AppEnvironment.development,
    };
  }

  /// Configure production and staging builds with:
  /// `--dart-define=API_BASE_URL=https://api.example.com`
  static String get apiBaseUrl {
    if (_baseUrlOverride.isNotEmpty) {
      return _baseUrlOverride;
    }

    if (environment == AppEnvironment.development) {
      return 'https://dummyjson.com';
    }

    throw StateError(
      'API_BASE_URL must be provided for the ${environment.name} environment.',
    );
  }

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 20);

  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
  };

  static bool get enableNetworkLogging => kDebugMode && isDevelopment;

  static bool get isDevelopment => environment == AppEnvironment.development;
}
