import '../flavors/flavor_config.dart';
import 'env_dev.dart';
import 'env_prod.dart';
import 'env_uat.dart';

/// Abstract environment configuration contract.
/// All environment values must be accessed via this type-safe contract.
abstract class AppEnv {
  const AppEnv();

  /// Target application flavor
  AppFlavor get flavor;

  /// Human-readable environment title
  String get environmentName;

  /// Application window / header title
  String get appTitle;

  /// REST API Base URL (Obfuscated)
  String get apiBaseUrl;

  /// Authorization Header Name (e.g. 'Authorization')
  String get authTokenHeader;

  /// Secret API Key (Obfuscated)
  String get apiKey;

  /// Whether HTTP wire-level logging is enabled
  bool get enableHttpLogging;

  /// Whether Crashlytics crash reporting is enabled
  bool get enableCrashlytics;

  /// Whether Analytics tracking is enabled
  bool get enableAnalytics;

  /// Whether L1/L2 multi-tier caching is enabled
  bool get enableOfflineCache;

  /// L1 RAM cache TTL in seconds
  int get cacheTtlSeconds;

  /// HTTP connect timeout in milliseconds
  int get connectTimeoutMs;

  /// HTTP receive timeout in milliseconds
  int get receiveTimeoutMs;

  /// Creates or resolves the [AppEnv] corresponding to the given [AppFlavor].
  static AppEnv forFlavor(AppFlavor flavor) {
    switch (flavor) {
      case AppFlavor.dev:
        return const EnvDev();
      case AppFlavor.uat:
        return const EnvUat();
      case AppFlavor.prod:
        return const EnvProd();
    }
  }

  /// Helper to decrypt an XOR-obfuscated byte list using a key table.
  static String decrypt(List<int> encrypted, List<int> key) {
    final result = List<int>.generate(
      encrypted.length,
      (i) => encrypted[i] ^ key[i % key.length],
    );
    return String.fromCharCodes(result);
  }

  /// Helper to encrypt a string into an XOR-obfuscated byte list.
  static List<int> encrypt(String value, List<int> key) {
    final bytes = value.codeUnits;
    return List<int>.generate(
      bytes.length,
      (i) => bytes[i] ^ key[i % key.length],
    );
  }
}
