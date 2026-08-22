// GENERATED CODE - DO NOT MODIFY BY HAND
part of 'env_prod.dart';

// **************************************************************************
// EnviedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _EnvProd {
  static const List<int> _enviedkeyapiBaseUrl = <int>[
    0x2E, 0x1B, 0x7C, 0x45, 0x30, 0x6D, 0x52, 0x0F, 0x71, 0x3A, 0x48, 0x14, 0x63, 0x57, 0x21, 0x0B,
  ];
  static final List<int> _envieddataapiBaseUrl = AppEnv.encrypt('https://api.enterprise.com/v1', _enviedkeyapiBaseUrl);
  static final String apiBaseUrl = AppEnv.decrypt(_envieddataapiBaseUrl, _enviedkeyapiBaseUrl);

  static const List<int> _enviedkeyauthTokenHeader = <int>[
    0x4B, 0x1F, 0x73, 0x2C, 0x58, 0x62, 0x0D, 0x3A, 0x71, 0x2E, 0x45, 0x60, 0x19,
  ];
  static final List<int> _envieddataauthTokenHeader = AppEnv.encrypt('Authorization', _enviedkeyauthTokenHeader);
  static final String authTokenHeader = AppEnv.decrypt(_envieddataauthTokenHeader, _enviedkeyauthTokenHeader);

  static const List<int> _enviedkeyapiKey = <int>[
    0x54, 0x2A, 0x0D, 0x71, 0x38, 0x6E, 0x1F, 0x43, 0x26, 0x5C, 0x02, 0x7B, 0x40, 0x19, 0x67, 0x3D, 0x5B, 0x21,
  ];
  static final List<int> _envieddataapiKey = AppEnv.encrypt('prod_sec_01e4f99a2c', _enviedkeyapiKey);
  static final String apiKey = AppEnv.decrypt(_envieddataapiKey, _enviedkeyapiKey);

  static const bool enableHttpLogging = false;
  static const bool enableCrashlytics = true;
  static const bool enableAnalytics = true;
  static const bool enableOfflineCache = true;
  static const int cacheTtlSeconds = 120;
  static const int connectTimeoutMs = 15000;
  static const int receiveTimeoutMs = 15000;
}
