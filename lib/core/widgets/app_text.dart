import 'package:deensathi/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

enum AppTextVariant {
  countdown,
  headline,
  title,
  section,
  body,
  label,
  caption,
}

/// The app's only text widget for normal text. Pick a variant; override
/// colour or weight only when the design needs it.
///
/// ```dart
/// AppText.title('আজকের নামাজ')
/// AppText.caption('শেষ আপডেট রাত ৮:৪০', color: AppColors.accentText)
/// ```
class AppText extends StatelessWidget {
  const AppText(
    this.text, {
    super.key,
    this.variant = AppTextVariant.body,
    this.color,
    this.weight,
    this.align,
    this.maxLines,
    this.overflow,
    this.semanticsLabel,
  });

  const AppText.countdown(
    this.text, {
    super.key,
    this.color,
    this.weight,
    this.align,
    this.maxLines = 1,
    this.overflow,
    this.semanticsLabel,
  }) : variant = AppTextVariant.countdown;

  const AppText.headline(
    this.text, {
    super.key,
    this.color,
    this.weight,
    this.align,
    this.maxLines,
    this.overflow,
    this.semanticsLabel,
  }) : variant = AppTextVariant.headline;

  const AppText.title(
    this.text, {
    super.key,
    this.color,
    this.weight,
    this.align,
    this.maxLines,
    this.overflow,
    this.semanticsLabel,
  }) : variant = AppTextVariant.title;

  const AppText.section(
    this.text, {
    super.key,
    this.color,
    this.weight,
    this.align,
    this.maxLines,
    this.overflow,
    this.semanticsLabel,
  }) : variant = AppTextVariant.section;

  const AppText.label(
    this.text, {
    super.key,
    this.color,
    this.weight,
    this.align,
    this.maxLines,
    this.overflow,
    this.semanticsLabel,
  }) : variant = AppTextVariant.label;

  const AppText.caption(
    this.text, {
    super.key,
    this.color,
    this.weight,
    this.align,
    this.maxLines,
    this.overflow,
    this.semanticsLabel,
  }) : variant = AppTextVariant.caption;

  final String text;
  final AppTextVariant variant;
  final Color? color;
  final FontWeight? weight;
  final TextAlign? align;
  final int? maxLines;
  final TextOverflow? overflow;
  final String? semanticsLabel;

  static TextStyle styleFor(AppTextVariant variant) {
    return switch (variant) {
      AppTextVariant.countdown => AppTextStyles.countdown,
      AppTextVariant.headline => AppTextStyles.headline,
      AppTextVariant.title => AppTextStyles.title,
      AppTextVariant.section => AppTextStyles.section,
      AppTextVariant.body => AppTextStyles.body,
      AppTextVariant.label => AppTextStyles.label,
      AppTextVariant.caption => AppTextStyles.caption,
    };
  }

  @override
  Widget build(BuildContext context) {
    final text = Text(
      this.text,
      style: styleFor(variant).copyWith(color: color, fontWeight: weight),
      textAlign: align,
      maxLines: maxLines,
      overflow: overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
      semanticsLabel: semanticsLabel,
    );
    // The countdown shrinks instead of overflowing at 200% system text size.
    if (variant == AppTextVariant.countdown) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: text,
      );
    }
    return text;
  }
}

/// Arabic text (Quran verses, duas). Always right-to-left in the Arabic font.
/// The text passed in must come unchanged from the source data.
class AppArabicText extends StatelessWidget {
  const AppArabicText(
    this.text, {
    super.key,
    this.fontSize = 26,
    this.color,
    this.align = TextAlign.right,
  });

  final String text;
  final double fontSize;
  final Color? color;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Text(
        text,
        locale: const Locale('ar'),
        textAlign: align,
        style: AppTextStyles.arabic.copyWith(fontSize: fontSize, color: color),
      ),
    );
  }
}
