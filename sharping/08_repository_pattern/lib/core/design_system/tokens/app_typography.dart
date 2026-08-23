import 'dart:io' show Platform;

import 'package:flutter/material.dart';

abstract class AppTypography {
  static const List<String> fallbackChain = [
    'Inter',
    'KantumruyPro',
    'NotoSansSC',
    'Roboto',
    'sans-serif',
  ];

  static const TextStyle displayLarge = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: fallbackChain,
    fontSize: 32.0,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.75,
    height: 1.25,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: fallbackChain,
    fontSize: 20.0,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.4,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: fallbackChain,
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.0,
    height: 1.45,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: fallbackChain,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.15,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: fallbackChain,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.25,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: 'Inter',
    fontFamilyFallback: fallbackChain,
    fontSize: 12.0,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    height: 1.4,
  );

  static AppTypographyData forLocale(Locale locale) {
    final lang = locale.languageCode.toLowerCase();
    if (lang == 'km') {
      const kmFallback = [
        'KantumruyPro',
        'Inter',
        'NotoSansSC',
        'Roboto',
        'sans-serif',
      ];
      return const AppTypographyData(
        fontFamily: 'KantumruyPro',
        fontFamilyFallback: kmFallback,
        displayLarge: TextStyle(
          fontFamily: 'KantumruyPro',
          fontFamilyFallback: kmFallback,
          fontSize: 32.0,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.0,
          height: 1.55,
        ),
        titleLarge: TextStyle(
          fontFamily: 'KantumruyPro',
          fontFamilyFallback: kmFallback,
          fontSize: 20.0,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.0,
          height: 1.55,
        ),
        titleMedium: TextStyle(
          fontFamily: 'KantumruyPro',
          fontFamilyFallback: kmFallback,
          fontSize: 16.0,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.0,
          height: 1.55,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'KantumruyPro',
          fontFamilyFallback: kmFallback,
          fontSize: 16.0,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.0,
          height: 1.6,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'KantumruyPro',
          fontFamilyFallback: kmFallback,
          fontSize: 14.0,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.0,
          height: 1.6,
        ),
        bodySmall: TextStyle(
          fontFamily: 'KantumruyPro',
          fontFamilyFallback: kmFallback,
          fontSize: 12.0,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.0,
          height: 1.55,
        ),
      );
    } else if (lang == 'zh') {
      const zhFallback = [
        'NotoSansSC',
        'Inter',
        'KantumruyPro',
        'Roboto',
        'sans-serif',
      ];
      return const AppTypographyData(
        fontFamily: 'NotoSansSC',
        fontFamilyFallback: zhFallback,
        displayLarge: TextStyle(
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: zhFallback,
          fontSize: 32.0,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.0,
          height: 1.35,
        ),
        titleLarge: TextStyle(
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: zhFallback,
          fontSize: 20.0,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.0,
          height: 1.45,
        ),
        titleMedium: TextStyle(
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: zhFallback,
          fontSize: 16.0,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.0,
          height: 1.45,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: zhFallback,
          fontSize: 16.0,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.0,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: zhFallback,
          fontSize: 14.0,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.0,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: zhFallback,
          fontSize: 12.0,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.0,
          height: 1.4,
        ),
      );
    }

    return const AppTypographyData(
      fontFamily: 'Inter',
      fontFamilyFallback: fallbackChain,
      displayLarge: displayLarge,
      titleLarge: titleLarge,
      titleMedium: titleMedium,
      bodyLarge: bodyLarge,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
    );
  }
  /// Android renders the same `sp` value ~1pt smaller visually than iOS `pt`.
  /// Apply a +1 sp nudge to body/label styles on Android to visually equalise.
  static const double androidBodyNudge = 1.0;

  /// Returns locale-adaptive + platform-adaptive [AppTypographyData].
  ///
  /// Composes:
  /// 1. Locale-specific line-heights (KM → 1.55+, ZH → 1.45+, EN → baseline).
  /// 2. Platform nudge on Android: body styles get +[androidBodyNudge] sp to
  ///    compensate for Android's slightly smaller rendered text at the same sp.
  ///
  /// **Usage** (from BuildContext):
  /// ```dart
  /// AppTypography.forLocaleAndPlatform(context.locale)
  /// ```
  static AppTypographyData forLocaleAndPlatform(
    Locale locale, {
    bool? isAndroid,
  }) {
    final base = forLocale(locale);
    final onAndroid = isAndroid ?? Platform.isAndroid;
    if (!onAndroid) return base;
    return _applyAndroidNudge(base);
  }

  /// Applies the Android +1sp body nudge to an [AppTypographyData] instance.
  static AppTypographyData _applyAndroidNudge(AppTypographyData data) {
    return AppTypographyData(
      fontFamily: data.fontFamily,
      fontFamilyFallback: data.fontFamilyFallback,
      displayLarge: data.displayLarge, // display: no nudge, large sizes are fine
      titleLarge: data.titleLarge,     // title: no nudge needed
      titleMedium: data.titleMedium,   // title: no nudge needed
      bodyLarge: data.bodyLarge.copyWith(
        fontSize: (data.bodyLarge.fontSize ?? 16.0) + androidBodyNudge,
      ),
      bodyMedium: data.bodyMedium.copyWith(
        fontSize: (data.bodyMedium.fontSize ?? 14.0) + androidBodyNudge,
      ),
      bodySmall: data.bodySmall.copyWith(
        fontSize: (data.bodySmall.fontSize ?? 12.0) + androidBodyNudge,
      ),
    );
  }
}

class AppTypographyData {
  const AppTypographyData({
    required this.fontFamily,
    required this.fontFamilyFallback,
    required this.displayLarge,
    required this.titleLarge,
    required this.titleMedium,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
  });

  final String fontFamily;
  final List<String> fontFamilyFallback;
  final TextStyle displayLarge;
  final TextStyle titleLarge;
  final TextStyle titleMedium;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;

  TextTheme toTextTheme() {
    return TextTheme(
      displayLarge: displayLarge,
      titleLarge: titleLarge,
      titleMedium: titleMedium,
      bodyLarge: bodyLarge,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
    );
  }
}
