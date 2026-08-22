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
