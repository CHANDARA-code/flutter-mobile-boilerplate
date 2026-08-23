import 'package:flutter/foundation.dart';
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

  static AppTypographyData forLocale(
    Locale locale, {
    TargetPlatform? platform,
  }) {
    final effectivePlatform = platform ?? defaultTargetPlatform;
    final isAndroid = effectivePlatform == TargetPlatform.android;
    final double bodyNudge = isAndroid ? 1.0 : 0.0;

    final lang = locale.languageCode.toLowerCase();
    if (lang == 'km') {
      const kmFallback = [
        'KantumruyPro',
        'Inter',
        'NotoSansSC',
        'Roboto',
        'sans-serif',
      ];
      return AppTypographyData(
        fontFamily: 'KantumruyPro',
        fontFamilyFallback: kmFallback,
        displayLarge: const TextStyle(
          fontFamily: 'KantumruyPro',
          fontFamilyFallback: kmFallback,
          fontSize: 32.0,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.0,
          height: 1.55,
        ),
        titleLarge: const TextStyle(
          fontFamily: 'KantumruyPro',
          fontFamilyFallback: kmFallback,
          fontSize: 20.0,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.0,
          height: 1.55,
        ),
        titleMedium: const TextStyle(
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
          fontSize: 16.0 + bodyNudge,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.0,
          height: 1.6,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'KantumruyPro',
          fontFamilyFallback: kmFallback,
          fontSize: 14.0 + bodyNudge,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.0,
          height: 1.6,
        ),
        bodySmall: TextStyle(
          fontFamily: 'KantumruyPro',
          fontFamilyFallback: kmFallback,
          fontSize: 12.0 + bodyNudge,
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
      return AppTypographyData(
        fontFamily: 'NotoSansSC',
        fontFamilyFallback: zhFallback,
        displayLarge: const TextStyle(
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: zhFallback,
          fontSize: 32.0,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.0,
          height: 1.35,
        ),
        titleLarge: const TextStyle(
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: zhFallback,
          fontSize: 20.0,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.0,
          height: 1.45,
        ),
        titleMedium: const TextStyle(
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
          fontSize: 16.0 + bodyNudge,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.0,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: zhFallback,
          fontSize: 14.0 + bodyNudge,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.0,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: zhFallback,
          fontSize: 12.0 + bodyNudge,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.0,
          height: 1.4,
        ),
      );
    }

    if (bodyNudge == 0.0) {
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

    return const AppTypographyData(
      fontFamily: 'Inter',
      fontFamilyFallback: fallbackChain,
      displayLarge: displayLarge,
      titleLarge: titleLarge,
      titleMedium: titleMedium,
      bodyLarge: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: fallbackChain,
        fontSize: 17.0,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: fallbackChain,
        fontSize: 15.0,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: fallbackChain,
        fontSize: 13.0,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        height: 1.4,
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
