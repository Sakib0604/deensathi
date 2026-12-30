import 'package:flutter/material.dart';

/// The ONLY file where colour values are written.
/// Everywhere else: `AppColors.primary` or `Theme.of(context).colorScheme`.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF1F3A7A); // cobalt
  static const Color primaryDark = Color(0xFF172C5E); // pressed, links on hover
  static const Color primarySoft = Color(
    0xFFE4E9F5,
  ); // selected rows, icon circles
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryMuted = Color(
    0xFFD4DAF0,
  ); // secondary text on cobalt
  static const Color onPrimaryTrack = Color(0x2EFFFFFF); // bar track on cobalt
  static const Color onPrimaryDivider = Color(0x33FFFFFF); // lines on cobalt

  // Accent (gold). Fills and icons only — for gold-toned TEXT use accentText.
  static const Color accent = Color(0xFFE0A231);
  static const Color accentText = Color(0xFF8A5A00);
  static const Color accentSoft = Color(0xFFFBF0DA);
  static const Color onAccentSoft = Color(0xFF5C3D00);

  // Neutrals
  static const Color background = Color(0xFFF3F6F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF13231F); // main text
  static const Color inkMuted = Color(0xFF50605B); // secondary text
  static const Color outline = Color(0xFFDCE4E0); // card borders
  static const Color divider = Color(0xFFEEF2F0); // list separators
  static const Color disabled = Color(0xFFB7C3BE);

  // States
  static const Color danger = Color(0xFF9E2A22);
}
