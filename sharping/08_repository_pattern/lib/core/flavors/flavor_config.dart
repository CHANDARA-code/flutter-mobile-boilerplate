import 'package:flutter/material.dart';
import '../env/app_env.dart';

/// Supported application flavors in the enterprise ecosystem.
enum AppFlavor {
  dev(
    name: 'dev',
    displayName: 'Development',
    bannerName: 'DEV',
    bannerColor: Color(0xFFE53935),
    bannerTextColor: Color(0xFFFFFFFF),
    showBanner: true,
  ),
  uat(
    name: 'uat',
    displayName: 'User Acceptance Testing',
    bannerName: 'UAT',
    bannerColor: Color(0xFFFB8C00),
    bannerTextColor: Color(0xFFFFFFFF),
    showBanner: true,
  ),
  prod(
    name: 'prod',
    displayName: 'Production',
    bannerName: 'PROD',
    bannerColor: Color(0xFF43A047),
    bannerTextColor: Color(0xFFFFFFFF),
    showBanner: false,
  );

  const AppFlavor({
    required this.name,
    required this.displayName,
    required this.bannerName,
    required this.bannerColor,
    required this.bannerTextColor,
    required this.showBanner,
  });

  final String name;
  final String displayName;
  final String bannerName;
  final Color bannerColor;
  final Color bannerTextColor;
  final bool showBanner;

  bool get isDev => this == AppFlavor.dev;
  bool get isUat => this == AppFlavor.uat;
  bool get isProd => this == AppFlavor.prod;

  /// Parses a string into an [AppFlavor] with case-insensitive fallback to [AppFlavor.dev].
  static AppFlavor fromString(String? value) {
    if (value == null || value.trim().isEmpty) return AppFlavor.dev;
    final normalized = value.trim().toLowerCase();
    return AppFlavor.values.firstWhere(
      (flavor) =>
          flavor.name == normalized ||
          flavor.bannerName.toLowerCase() == normalized,
      orElse: () => AppFlavor.dev,
    );
  }
}

/// Global configuration singleton holding active flavor and environment secrets.
class FlavorConfig {

  FlavorConfig._({
    required this.flavor,
    required this.env,
    this.customShowBanner,
    this.bannerLocation = BannerLocation.topStart,
    this.customValues = const {},
    DateTime? initializedAt,
  }) : initializedAt = initializedAt ?? DateTime.now();
  final AppFlavor flavor;
  final AppEnv env;
  final bool? customShowBanner;
  final BannerLocation bannerLocation;
  final Map<String, dynamic> customValues;
  final DateTime initializedAt;

  static FlavorConfig? _instance;

  /// Initializes the global flavor configuration.
  /// Overwrites any existing instance.
  static FlavorConfig initialize({
    required AppFlavor flavor,
    required AppEnv env,
    bool? showBanner,
    BannerLocation bannerLocation = BannerLocation.topStart,
    Map<String, dynamic> customValues = const {},
  }) {
    _instance = FlavorConfig._(
      flavor: flavor,
      env: env,
      customShowBanner: showBanner,
      bannerLocation: bannerLocation,
      customValues: customValues,
    );
    return _instance!;
  }

  /// Active instance of [FlavorConfig].
  /// Throws [StateError] if [initialize] has not been called.
  static FlavorConfig get instance {
    final current = _instance;
    if (current == null) {
      throw StateError(
        'FlavorConfig has not been initialized. '
        'Ensure FlavorConfig.initialize(...) or bootstrapApp(...) is invoked before accessing FlavorConfig.instance.',
      );
    }
    return current;
  }

  /// Whether [FlavorConfig] has been initialized.
  static bool get isInitialized => _instance != null;

  /// Resets the singleton instance. Intended solely for unit & widget test isolation.
  @visibleForTesting
  static void reset() {
    _instance = null;
  }

  // --- Convenience Properties ---
  bool get showBanner => customShowBanner ?? flavor.showBanner;

  static AppFlavor get currentFlavor => instance.flavor;
  static AppEnv get currentEnv => instance.env;
  static bool get isDev => instance.flavor.isDev;
  static bool get isUat => instance.flavor.isUat;
  static bool get isProd => instance.flavor.isProd;
  static String get appTitle => instance.env.appTitle;
  static String get apiBaseUrl => instance.env.apiBaseUrl;
  static bool get enableLogging => instance.env.enableHttpLogging;
}
