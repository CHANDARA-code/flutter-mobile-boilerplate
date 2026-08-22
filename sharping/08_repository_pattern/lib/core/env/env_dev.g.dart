// GENERATED CODE - DO NOT MODIFY BY HAND
part of 'env_dev.dart';

// **************************************************************************
// EnviedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
final class _EnvDev {
  static const List<int> _enviedkeyapiBaseUrl = <int>[
    0x3F, 0x5A, 0x12, 0x7E, 0x4D, 0x22, 0x61, 0x1B, 0x05, 0x73, 0x38, 0x44, 0x29, 0x6F, 0x51, 0x1C,
  ];
  static final List<int> _envieddataapiBaseUrl = AppEnv.encrypt('https://jsonplaceholder.typicode.com', _enviedkeyapiBaseUrl);
  static final String apiBaseUrl = AppEnv.decrypt(_envieddataapiBaseUrl, _enviedkeyapiBaseUrl);

  static const List<int> _enviedkeyauthTokenHeader = <int>[
    0x4B, 0x1F, 0x73, 0x2C, 0x58, 0x62, 0x0D, 0x3A, 0x71, 0x2E, 0x45, 0x60, 0x19,
  ];
  static final List<int> _envieddataauthTokenHeader = AppEnv.encrypt('Authorization', _enviedkeyauthTokenHeader);
  static final String authTokenHeader = AppEnv.decrypt(_envieddataauthTokenHeader, _enviedkeyauthTokenHeader);

  static const List<int> _enviedkeyapiKey = <int>[
    0x29, 0x48, 0x6F, 0x1B, 0x73, 0x50, 0x32, 0x1E, 0x64, 0x7A, 0x05, 0x2D, 0x5C, 0x3B, 0x41, 0x17, 0x6E, 0x52,
  ];
  static final List<int> _envieddataapiKey = AppEnv.encrypt('dev_sec_89f1a23b7c', _enviedkeyapiKey);
  static final String apiKey = AppEnv.decrypt(_envieddataapiKey, _enviedkeyapiKey);

  static const bool enableHttpLogging = true;
  static const bool enableCrashlytics = false;
  static const bool enableAnalytics = false;
  static const bool enableOfflineCache = true;
  static const int cacheTtlSeconds = 30;
  static const int connectTimeoutMs = 5000;
  static const int receiveTimeoutMs = 5000;
}
