import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'bootstrap_failure_app.dart';
import 'core/config/app_config.dart';
import 'core/services/notification_service.dart';
import 'core/storage/cache_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await _bootstrap();
  } on Object catch (error, stackTrace) {
    _reportBootstrapError(error, stackTrace);
    _runBootstrapFailure(error: error);
  }
}

Future<void> _bootstrap() async {
  await EasyLocalization.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } on Object catch (error, stackTrace) {
    _reportBootstrapError(error, stackTrace);
    _runBootstrapFailure(error: error);
    return;
  }

  final config = AppConfig.fromEnvironment();
  if (config.missingBootstrapValues.isNotEmpty) {
    _runBootstrapFailure(
      missingKeys: config.missingBootstrapValues,
      warningKeys: config.missingServiceValues,
    );
    return;
  }

  final firebaseEnabled = await _initializeFirebaseIfConfigured();

  await Hive.initFlutter();
  final cacheService = CacheService();
  await cacheService.init();

  await Supabase.initialize(
    url: config.supabaseUrl,
    anonKey: config.supabaseAnonKey,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );

  var notificationService = NotificationService(enabled: firebaseEnabled);
  try {
    await notificationService.init();
  } on Object catch (error, stackTrace) {
    _reportBootstrapError(error, stackTrace);
    notificationService = NotificationService(enabled: false);
  }

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        cacheServiceProvider.overrideWithValue(cacheService),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: EasyLocalization(
        supportedLocales: AppConfig.supportedLocales,
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        child: const KisanApp(),
      ),
    ),
  );
}

Future<bool> _initializeFirebaseIfConfigured() async {
  final webOptions = kIsWeb ? _firebaseWebOptionsFromEnvironment() : null;
  if (kIsWeb && webOptions == null) {
    if (kDebugMode) {
      debugPrint('Firebase web config not found. Push notifications disabled.');
    }
    return false;
  }

  try {
    await Firebase.initializeApp(options: webOptions);
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    return true;
  } on Object catch (error, stackTrace) {
    _reportBootstrapError(error, stackTrace);
    return false;
  }
}

FirebaseOptions? _firebaseWebOptionsFromEnvironment() {
  final apiKey = _envValue('FIREBASE_API_KEY');
  final appId = _envValue('FIREBASE_APP_ID');
  final messagingSenderId = _envValue('FIREBASE_MESSAGING_SENDER_ID');
  final projectId = _envValue('FIREBASE_PROJECT_ID');

  if (!AppConfig.isUsableValue(apiKey) ||
      !AppConfig.isUsableValue(appId) ||
      !AppConfig.isUsableValue(messagingSenderId) ||
      !AppConfig.isUsableValue(projectId)) {
    return null;
  }

  return FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    authDomain: _optionalEnvValue('FIREBASE_AUTH_DOMAIN'),
    storageBucket: _optionalEnvValue('FIREBASE_STORAGE_BUCKET'),
    measurementId: _optionalEnvValue('FIREBASE_MEASUREMENT_ID'),
  );
}

String _envValue(String key) => dotenv.env[key]?.trim() ?? '';

String? _optionalEnvValue(String key) {
  final value = _envValue(key);
  return value.isEmpty ? null : value;
}

void _reportBootstrapError(Object error, StackTrace stackTrace) {
  FlutterError.reportError(
    FlutterErrorDetails(
      exception: error,
      stack: stackTrace,
      library: 'app_bootstrap',
    ),
  );
  if (kDebugMode) {
    debugPrint('Bootstrap warning: $error');
  }
}

void _runBootstrapFailure({
  Object? error,
  List<String> missingKeys = const <String>[],
  List<String> warningKeys = const <String>[],
}) {
  runApp(
    BootstrapFailureApp(
      error: error,
      missingKeys: missingKeys,
      warningKeys: warningKeys,
    ),
  );
}
