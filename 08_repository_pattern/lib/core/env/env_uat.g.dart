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
  static const List<int> _envieddataapiBaseUrl = <int>[
    0x54, 0x36, 0x17, 0x5D, 0x22, 0x44, 0x1B, 0x26, 0x16, 0x4E, 0x2C, 0x3C, 0x16, 0x4E, 0x29, 0x35,
    0x79, 0x24, 0x17, 0x48, 0x23, 0x0E, 0x46, 0x60, 0x18, 0x4A, 0x6E, 0x71, 0x18, 0x4B, 0x6F, 0x6D,
    0x2D,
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
    0x31, 0x56, 0x7A, 0x1F, 0x4B, 0x6C, 0x20, 0x15, 0x78, 0x3D, 0x49, 0x22, 0x6E, 0x50, 0x1A, 0x7F, 0x24, 0x68,
  ];
  static const List<int> _envieddataapiKey = <int>[
    0x44, 0x37, 0x0E, 0x40, 0x38, 0x09, 0x43, 0x4A, 0x41, 0x04, 0x3B, 0x11, 0x0D, 0x64, 0x2B, 0x1A, 0x1C, 0x0C,
  ];
  static final String apiKey = String.fromCharCodes(
    List<int>.generate(
      _envieddataapiKey.length,
      (int i) => _envieddataapiKey[i] ^ _enviedkeyapiKey[i % _enviedkeyapiKey.length],
    ),
  );

  static const bool enableHttpLogging = true;
  static const bool enableCrashlytics = true;
  static const bool enableAnalytics = true;
  static const bool enableOfflineCache = true;
  static const int cacheTtlSeconds = 60;
  static const int connectTimeoutMs = 10000;
  static const int receiveTimeoutMs = 10000;
}
