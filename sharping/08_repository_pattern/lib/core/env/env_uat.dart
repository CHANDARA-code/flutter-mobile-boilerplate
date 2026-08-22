import 'package:envied/envied.dart';
import '../flavors/flavor_config.dart';
import 'app_env.dart';

part 'env_uat.g.dart';

@Envied(path: '.env.uat', requireEnvFile: false, obfuscate: true)
class EnvUat extends AppEnv {
  const EnvUat();

  @override
  AppFlavor get flavor => AppFlavor.uat;

  @override
  String get environmentName => 'UAT';

  @override
  String get appTitle => 'Enterprise App (UAT)';

  @override
  @EnviedField(varName: 'API_BASE_URL', defaultValue: 'https://uat.api.enterprise.com/v1', obfuscate: true)
  String get apiBaseUrl => _EnvUat.apiBaseUrl;

  @override
  @EnviedField(varName: 'AUTH_TOKEN_HEADER', defaultValue: 'Authorization', obfuscate: true)
  String get authTokenHeader => _EnvUat.authTokenHeader;

  @override
  @EnviedField(varName: 'API_KEY', defaultValue: 'uat_sec_99b3c41e8d', obfuscate: true)
  String get apiKey => _EnvUat.apiKey;

  @override
  @EnviedField(varName: 'ENABLE_HTTP_LOGGING', defaultValue: true)
  bool get enableHttpLogging => _EnvUat.enableHttpLogging;

  @override
  @EnviedField(varName: 'ENABLE_CRASHLYTICS', defaultValue: true)
  bool get enableCrashlytics => _EnvUat.enableCrashlytics;

  @override
  @EnviedField(varName: 'ENABLE_ANALYTICS', defaultValue: true)
  bool get enableAnalytics => _EnvUat.enableAnalytics;

  @override
  @EnviedField(varName: 'ENABLE_OFFLINE_CACHE', defaultValue: true)
  bool get enableOfflineCache => _EnvUat.enableOfflineCache;

  @override
  @EnviedField(varName: 'CACHE_TTL_SECONDS', defaultValue: 60)
  int get cacheTtlSeconds => _EnvUat.cacheTtlSeconds;

  @override
  @EnviedField(varName: 'CONNECT_TIMEOUT_MS', defaultValue: 10000)
  int get connectTimeoutMs => _EnvUat.connectTimeoutMs;

  @override
  @EnviedField(varName: 'RECEIVE_TIMEOUT_MS', defaultValue: 10000)
  int get receiveTimeoutMs => _EnvUat.receiveTimeoutMs;
}
