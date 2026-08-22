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
  static const List<int> _envieddataapiBaseUrl = <int>[
    0x46, 0x6F, 0x08, 0x35, 0x43, 0x57, 0x7D, 0x20, 0x10, 0x4A, 0x21, 0x3A, 0x06, 0x29, 0x55, 0x6E,
    0x4C, 0x6B, 0x0E, 0x2C, 0x43, 0x08, 0x7C, 0x6C, 0x1E, 0x57, 0x7F, 0x66, 0x52,
  ];
  static final String apiBaseUrl = String.fromCharCodes(
    List<int>.generate(
      _envieddataapiBaseUrl.length,
      (int i) => _envieddataapiBaseUrl[i] ^ _enviedkeyapiBaseUrl[i % _enviedkeyapiBaseUrl.length],
    ),
  );

  static const List<int> _enviedkeyauthTokenHeader = <int>[
    0x4B, 0x1F, 0x73, 0x2C, 0x58, 0x62, 0x0D, 0x3A, 0x71, 0x2E, 0x45, 0x60, 0x19,
  ];
  static const List<int> _envieddataauthTokenHeader = <int>[
    0x0A, 0x6A, 0x07, 0x44, 0x37, 0x10, 0x64, 0x50, 0x10, 0x4A, 0x2C, 0x0F, 0x77,
  ];
  static final String authTokenHeader = String.fromCharCodes(
    List<int>.generate(
      _envieddataauthTokenHeader.length,
      (int i) => _envieddataauthTokenHeader[i] ^ _enviedkeyauthTokenHeader[i % _enviedkeyauthTokenHeader.length],
    ),
  );

  static const List<int> _enviedkeyapiKey = <int>[
    0x54, 0x2A, 0x0D, 0x71, 0x38, 0x6E, 0x1F, 0x43, 0x26, 0x5C, 0x02, 0x7B, 0x40, 0x19, 0x67, 0x3D, 0x5B, 0x21,
  ];
  static const List<int> _envieddataapiKey = <int>[
    0x24, 0x58, 0x62, 0x15, 0x47, 0x1D, 0x7A, 0x20, 0x73, 0x6C, 0x33, 0x1E, 0x14, 0x77, 0x5E, 0x04, 0x2A, 0x53,
    0x37,
  ];
  static final String apiKey = String.fromCharCodes(
    List<int>.generate(
      _envieddataapiKey.length,
      (int i) => _envieddataapiKey[i] ^ _enviedkeyapiKey[i % _enviedkeyapiKey.length],
    ),
  );

  static const bool enableHttpLogging = false;
  static const bool enableCrashlytics = true;
  static const bool enableAnalytics = true;
  static const bool enableOfflineCache = true;
  static const int cacheTtlSeconds = 120;
  static const int connectTimeoutMs = 15000;
  static const int receiveTimeoutMs = 15000;
}
