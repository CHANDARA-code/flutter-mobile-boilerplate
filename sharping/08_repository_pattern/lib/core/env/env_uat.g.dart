// GENERATED CODE - DO NOT MODIFY BY HAND
part of 'env_uat.dart';

// **************************************************************************
// EnviedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _EnvUat {
  static const List<int> _enviedkeyapiBaseUrl = <int>[
    0x1C, 0x4A, 0x63, 0x2D, 0x51, 0x7E, 0x34, 0x09, 0x6B, 0x2F, 0x58, 0x12, 0x77, 0x3E, 0x40, 0x1B,
  ];
  static final List<int> _envieddataapiBaseUrl = AppEnv.encrypt('https://uat.api.enterprise.com/v1', _enviedkeyapiBaseUrl);
  static final String apiBaseUrl = AppEnv.decrypt(_envieddataapiBaseUrl, _enviedkeyapiBaseUrl);

  static const List<int> _enviedkeyauthTokenHeader = <int>[
    0x4B, 0x1F, 0x73, 0x2C, 0x58, 0x62, 0x0D, 0x3A, 0x71, 0x2E, 0x45, 0x60, 0x19,
  ];
  static final List<int> _envieddataauthTokenHeader = AppEnv.encrypt('Authorization', _enviedkeyauthTokenHeader);
  static final String authTokenHeader = AppEnv.decrypt(_envieddataauthTokenHeader, _enviedkeyauthTokenHeader);

  static const List<int> _enviedkeyapiKey = <int>[
    0x31, 0x56, 0x7A, 0x1F, 0x4B, 0x6C, 0x20, 0x15, 0x78, 0x3D, 0x49, 0x22, 0x6E, 0x50, 0x1A, 0x7F, 0x24, 0x68,
  ];
  static final List<int> _envieddataapiKey = AppEnv.encrypt('uat_sec_99b3c41e8d', _enviedkeyapiKey);
  static final String apiKey = AppEnv.decrypt(_envieddataapiKey, _enviedkeyapiKey);

  static const bool enableHttpLogging = true;
  static const bool enableCrashlytics = true;
  static const bool enableAnalytics = true;
  static const bool enableOfflineCache = true;
  static const int cacheTtlSeconds = 60;
  static const int connectTimeoutMs = 10000;
  static const int receiveTimeoutMs = 10000;
}
