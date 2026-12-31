import 'package:deensathi/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Font family names, matching the `fonts:` section of pubspec.yaml.
abstract final class AppFonts {
  static const String bangla = 'HindSiliguri'; // also covers Latin text
  static const String arabic = 'Amiri'; // Quran and duas

  /// Hind Siliguri has no Arabic letters, which footnotes quote.
  static const List<String> fallback = [arabic];
}

/// The type scale from the style guide. Widgets use these through [AppText],
/// never by writing `TextStyle(fontSize: ...)` themselves.
abstract final class AppTextStyles {
  static const TextStyle countdown = TextStyle(
    fontFamily: AppFonts.bangla,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 46,
    fontWeight: FontWeight.w700,
    height: 1.1,
    color: AppColors.ink,
  );

  static const TextStyle headline = TextStyle(
    fontFamily: AppFonts.bangla,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.ink,
  );

  static const TextStyle title = TextStyle(
    fontFamily: AppFonts.bangla,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.ink,
  );

  static const TextStyle section = TextStyle(
    fontFamily: AppFonts.bangla,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.4,
    color: AppColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.bangla,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.ink,
  );

  static const TextStyle label = TextStyle(
    fontFamily: AppFonts.bangla,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.ink,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: AppFonts.bangla,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.inkMuted,
  );

  static const TextStyle button = TextStyle(
    fontFamily: AppFonts.bangla,
    fontFamilyFallback: AppFonts.fallback,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static const TextStyle arabic = TextStyle(
    fontFamily: AppFonts.arabic,
    fontSize: 26,
    fontWeight: FontWeight.w400,
    height: 1.9,
    color: AppColors.ink,
  );

  /// Arabic sizes: ayah text (scaled by the reader's text size) and the
  /// Arabic surah name in lists.
  static const double arabicSize = 26;
  static const double arabicNameSize = 20;
  static const double arabicDhikrSize = 34;
}
