import 'package:envied/envied.dart';
import '../flavors/flavor_config.dart';
import 'app_env.dart';

part 'env_dev.g.dart';

@Envied(path: '.env.dev', requireEnvFile: false, obfuscate: true)
class EnvDev extends AppEnv {
  const EnvDev();

  @override
  AppFlavor get flavor => AppFlavor.dev;

  @override
  String get environmentName => 'Development';

  @override
  String get appTitle => 'Enterprise App (Dev)';

  @override
  @EnviedField(varName: 'API_BASE_URL', defaultValue: 'https://jsonplaceholder.typicode.com', obfuscate: true)
  String get apiBaseUrl => _EnvDev.apiBaseUrl;

  @override
  @EnviedField(varName: 'AUTH_TOKEN_HEADER', defaultValue: 'Authorization', obfuscate: true)
  String get authTokenHeader => _EnvDev.authTokenHeader;

  @override
  @EnviedField(varName: 'API_KEY', defaultValue: 'dev_sec_89f1a23b7c', obfuscate: true)
  String get apiKey => _EnvDev.apiKey;

  @override
  @EnviedField(varName: 'ENABLE_HTTP_LOGGING', defaultValue: true)
  bool get enableHttpLogging => _EnvDev.enableHttpLogging;

  @override
  @EnviedField(varName: 'ENABLE_CRASHLYTICS', defaultValue: false)
  bool get enableCrashlytics => _EnvDev.enableCrashlytics;

  @override
  @EnviedField(varName: 'ENABLE_ANALYTICS', defaultValue: false)
  bool get enableAnalytics => _EnvDev.enableAnalytics;

  @override
  @EnviedField(varName: 'ENABLE_OFFLINE_CACHE', defaultValue: true)
  bool get enableOfflineCache => _EnvDev.enableOfflineCache;

  @override
  @EnviedField(varName: 'CACHE_TTL_SECONDS', defaultValue: 30)
  int get cacheTtlSeconds => _EnvDev.cacheTtlSeconds;

  @override
  @EnviedField(varName: 'CONNECT_TIMEOUT_MS', defaultValue: 5000)
  int get connectTimeoutMs => _EnvDev.connectTimeoutMs;

  @override
  @EnviedField(varName: 'RECEIVE_TIMEOUT_MS', defaultValue: 5000)
  int get receiveTimeoutMs => _EnvDev.receiveTimeoutMs;
}
