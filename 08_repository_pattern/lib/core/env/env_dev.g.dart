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
  static const List<int> _envieddataapiBaseUrl = <int>[
    0x57, 0x2E, 0x66, 0x0E, 0x3E, 0x18, 0x4E, 0x44, 0x6F, 0x00, 0x57, 0x2A, 0x49, 0x03, 0x30, 0x77,
    0x52, 0x2E, 0x7D, 0x12, 0x29, 0x47, 0x13, 0x35, 0x71, 0x0A, 0x48, 0x2D, 0x4A, 0x00, 0x35, 0x71,
    0x51, 0x39, 0x7D, 0x13, 0x2E,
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
    0x29, 0x48, 0x6F, 0x1B, 0x73, 0x50, 0x32, 0x1E, 0x64, 0x7A, 0x05, 0x2D, 0x5C, 0x3B, 0x41, 0x17, 0x6E, 0x52,
  ];
  static const List<int> _envieddataapiKey = <int>[
    0x4D, 0x2D, 0x19, 0x44, 0x00, 0x35, 0x51, 0x41, 0x5C, 0x43, 0x63, 0x1C, 0x05, 0x09, 0x72, 0x75, 0x59, 0x31,
  ];
  static final String apiKey = String.fromCharCodes(
    List<int>.generate(
      _envieddataapiKey.length,
      (int i) => _envieddataapiKey[i] ^ _enviedkeyapiKey[i % _enviedkeyapiKey.length],
    ),
  );

  static const bool enableHttpLogging = true;
  static const bool enableCrashlytics = false;
  static const bool enableAnalytics = false;
  static const bool enableOfflineCache = true;
  static const int cacheTtlSeconds = 30;
  static const int connectTimeoutMs = 5000;
  static const int receiveTimeoutMs = 5000;
}
