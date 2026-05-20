import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/app_exception.dart';

final appConfigProvider = Provider<AppConfig>((ref) {
  throw StateError('AppConfig must be overridden during bootstrap.');
});

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.googleMapsApiKey,
    required this.advisoryApiBaseUrl,
    required this.weatherApiBaseUrl,
    required this.satelliteApiBaseUrl,
  });

  static const supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  final String environment;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final String googleMapsApiKey;
  final String advisoryApiBaseUrl;
  final String weatherApiBaseUrl;
  final String satelliteApiBaseUrl;

  bool get isProduction => environment == 'production';

  bool get hasSupabaseUrl => _isUsable(supabaseUrl);
  bool get hasSupabaseAnonKey => _isUsable(supabaseAnonKey);
  bool get hasGoogleMapsApiKey => _isUsable(googleMapsApiKey);
  bool get isSupabaseConfigured => hasSupabaseUrl && hasSupabaseAnonKey;

  List<String> get missingBootstrapValues => <String>[
    if (!hasSupabaseUrl) 'SUPABASE_URL',
    if (isProduction && !hasSupabaseAnonKey) 'SUPABASE_ANON_KEY',
    if (isProduction && !hasGoogleMapsApiKey) 'GOOGLE_MAPS_API_KEY',
  ];

  List<String> get missingServiceValues => <String>[
    if (!hasSupabaseAnonKey) 'SUPABASE_ANON_KEY',
    if (!hasGoogleMapsApiKey) 'GOOGLE_MAPS_API_KEY',
  ];

  factory AppConfig.fromEnvironment({bool validate = false}) {
    final config = AppConfig(
      environment: dotenv.env['APP_ENV'] ?? 'development',
      supabaseUrl: dotenv.env['SUPABASE_URL'] ?? '',
      supabaseAnonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
      googleMapsApiKey: dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '',
      advisoryApiBaseUrl: dotenv.env['ADVISORY_API_BASE_URL'] ?? '',
      weatherApiBaseUrl: dotenv.env['WEATHER_API_BASE_URL'] ?? '',
      satelliteApiBaseUrl: dotenv.env['SATELLITE_API_BASE_URL'] ?? '',
    );
    if (validate) config.validate();
    return config;
  }

  void validate() {
    final missing = missingBootstrapValues;

    if (missing.isNotEmpty) {
      throw ConfigurationException(
        'Missing required environment values: ${missing.join(', ')}',
      );
    }
  }

  static bool isUsableValue(String value) {
    final normalized = value.trim().toLowerCase();
    return normalized.isNotEmpty &&
        !normalized.contains('your-') &&
        !normalized.contains('replace-');
  }

  bool _isUsable(String value) => isUsableValue(value);
}
