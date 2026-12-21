import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment profiles supported by the mobile application.
enum AppEnvironment {
  dev('dev'),
  staging('staging'),
  prod('prod');

  const AppEnvironment(this.wireName);

  /// Short lowercase identifier (`dev`, `staging`, `prod`).
  final String wireName;
}

/// Resolves active environment and API Base URL across `--dart-define`,
/// `--dart-define-from-file`, and `.env` without editing application code.
class AppEnv {
  AppEnv._();

  static const String _compileTimeEnv = String.fromEnvironment('APP_ENV');
  static const String _compileTimeLegacyEnv = String.fromEnvironment('ENV');
  static const String _compileTimeBaseUrl = String.fromEnvironment('BASE_URL');

  /// Normalizes labels like `'production'` or `'test'` into [AppEnvironment].
  static AppEnvironment parseEnvironment(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    switch (normalized) {
      case 'prod':
      case 'production':
      case 'release':
        return AppEnvironment.prod;
      case 'staging':
      case 'stage':
      case 'test':
        return AppEnvironment.staging;
      case 'dev':
      case 'development':
      case 'local':
      default:
        return AppEnvironment.dev;
    }
  }

  /// Trims whitespace and removes any trailing `/` so endpoint paths join cleanly.
  static String normalizeBaseUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  static Map<String, String> get _safeDotenv =>
      dotenv.isInitialized ? dotenv.env : const <String, String>{};

  static bool get _defaultIsAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Pure helper for determining active environment (safe for unit tests).
  static AppEnvironment resolveEnvironment({
    String? compileTimeEnv,
    String? compileTimeLegacyEnv,
    Map<String, String>? envMap,
  }) {
    final ct = (compileTimeEnv ?? '').trim();
    if (ct.isNotEmpty) return parseEnvironment(ct);

    final ctLegacy = (compileTimeLegacyEnv ?? '').trim();
    if (ctLegacy.isNotEmpty) return parseEnvironment(ctLegacy);

    final fileEnv = (envMap?['APP_ENV'] ?? envMap?['ENV'] ?? '').trim();
    if (fileEnv.isNotEmpty) return parseEnvironment(fileEnv);

    return AppEnvironment.dev;
  }

  /// Pure helper for resolving API Base URL (safe for unit tests).
  ///
  /// Priority order:
  /// 1. `--dart-define=BASE_URL=...`
  /// 2. Explicit `--dart-define=APP_ENV=dev|staging|prod` selecting `BASE_URL_<ENV>` in `.env`
  /// 3. `.env` `BASE_URL`, then `.env` `BASE_URL_<ENV>` matching `.env` `APP_ENV`
  /// 4. Localhost emulator fallback (`10.0.2.2:3000/api` on Android)
  static String resolveBaseUrl({
    String? compileTimeBaseUrl,
    String? compileTimeEnv,
    String? compileTimeLegacyEnv,
    Map<String, String>? envMap,
    bool? isAndroid,
  }) {
    final ctUrl = normalizeBaseUrl(compileTimeBaseUrl ?? '');
    if (ctUrl.isNotEmpty) {
      return ctUrl;
    }

    final map = envMap ?? const <String, String>{};
    final activeEnv = resolveEnvironment(
      compileTimeEnv: compileTimeEnv,
      compileTimeLegacyEnv: compileTimeLegacyEnv,
      envMap: map,
    );

    final hasCtEnv = (compileTimeEnv ?? '').trim().isNotEmpty ||
        (compileTimeLegacyEnv ?? '').trim().isNotEmpty;

    final envSpecificKey = switch (activeEnv) {
      AppEnvironment.prod => 'BASE_URL_PROD',
      AppEnvironment.staging => 'BASE_URL_STAGING',
      AppEnvironment.dev => 'BASE_URL_DEV',
    };

    final envSpecificUrl = normalizeBaseUrl(map[envSpecificKey] ?? '');
    final directDotenvUrl = normalizeBaseUrl(map['BASE_URL'] ?? '');

    if (hasCtEnv) {
      if (envSpecificUrl.isNotEmpty) return envSpecificUrl;
      if (directDotenvUrl.isNotEmpty) return directDotenvUrl;
    } else {
      if (directDotenvUrl.isNotEmpty) return directDotenvUrl;
      if (envSpecificUrl.isNotEmpty) return envSpecificUrl;
    }

    final android = isAndroid ?? _defaultIsAndroid;
    return android ? 'http://10.0.2.2:3000/api' : 'http://localhost:3000/api';
  }

  /// Currently active environment profile.
  static AppEnvironment get current => resolveEnvironment(
        compileTimeEnv: _compileTimeEnv,
        compileTimeLegacyEnv: _compileTimeLegacyEnv,
        envMap: _safeDotenv,
      );

  /// Short wire name of the active environment (`dev`, `staging`, or `prod`).
  static String get environmentName => current.wireName;

  /// True when running against the Production profile.
  static bool get isProduction => current == AppEnvironment.prod;

  /// True when running against Staging / Test cloud profile.
  static bool get isStaging => current == AppEnvironment.staging;

  /// True when running against Local Dev profile.
  static bool get isDev => current == AppEnvironment.dev;

  /// Resolved backend API base URL for all HTTP services and clients.
  static String get baseUrl => resolveBaseUrl(
        compileTimeBaseUrl: _compileTimeBaseUrl,
        compileTimeEnv: _compileTimeEnv,
        compileTimeLegacyEnv: _compileTimeLegacyEnv,
        envMap: _safeDotenv,
        isAndroid: _defaultIsAndroid,
      );
}
