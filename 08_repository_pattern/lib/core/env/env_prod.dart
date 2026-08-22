import 'package:envied/envied.dart';
import '../flavors/flavor_config.dart';
import 'app_env.dart';

part 'env_prod.g.dart';

@Envied(path: '.env.prod', requireEnvFile: false, obfuscate: true)
class EnvProd extends AppEnv {
  const EnvProd();

  @override
  AppFlavor get flavor => AppFlavor.prod;

  @override
  String get environmentName => 'Production';

  @override
  String get appTitle => 'Enterprise App';

  @override
  @EnviedField(varName: 'API_BASE_URL', defaultValue: 'https://api.enterprise.com/v1', obfuscate: true)
  String get apiBaseUrl => _EnvProd.apiBaseUrl;

  @override
  @EnviedField(varName: 'AUTH_TOKEN_HEADER', defaultValue: 'Authorization', obfuscate: true)
  String get authTokenHeader => _EnvProd.authTokenHeader;

  @override
  @EnviedField(varName: 'API_KEY', defaultValue: 'prod_sec_01e4f99a2c', obfuscate: true)
  String get apiKey => _EnvProd.apiKey;

  @override
  @EnviedField(varName: 'ENABLE_HTTP_LOGGING', defaultValue: false)
  bool get enableHttpLogging => _EnvProd.enableHttpLogging;

  @override
  @EnviedField(varName: 'ENABLE_CRASHLYTICS', defaultValue: true)
  bool get enableCrashlytics => _EnvProd.enableCrashlytics;

  @override
  @EnviedField(varName: 'ENABLE_ANALYTICS', defaultValue: true)
  bool get enableAnalytics => _EnvProd.enableAnalytics;

  @override
  @EnviedField(varName: 'ENABLE_OFFLINE_CACHE', defaultValue: true)
  bool get enableOfflineCache => _EnvProd.enableOfflineCache;

  @override
  @EnviedField(varName: 'CACHE_TTL_SECONDS', defaultValue: 120)
  int get cacheTtlSeconds => _EnvProd.cacheTtlSeconds;

  @override
  @EnviedField(varName: 'CONNECT_TIMEOUT_MS', defaultValue: 15000)
  int get connectTimeoutMs => _EnvProd.connectTimeoutMs;

  @override
  @EnviedField(varName: 'RECEIVE_TIMEOUT_MS', defaultValue: 15000)
  int get receiveTimeoutMs => _EnvProd.receiveTimeoutMs;
}
