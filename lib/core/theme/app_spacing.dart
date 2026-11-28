import 'package:flutter/widgets.dart';

/// Spacing scale. Use these instead of raw numbers in padding and gaps.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  /// Side padding of a phone screen (16 below 380 wide, 20 above).
  static double screen(double width) => width < 380 ? md : lg;

  /// Minimum tappable size on every platform.
  static const double minTouchTarget = 48;
}

abstract final class AppRadius {
  static const double input = 12;
  static const double card = 16;
  static const double hero = 20;

  static const BorderRadius inputAll = BorderRadius.all(Radius.circular(input));
  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(card));
  static const BorderRadius heroAll = BorderRadius.all(Radius.circular(hero));
}

/// Width breakpoints from the "Responsive layout" board.
abstract final class AppBreakpoints {
  static const double medium = 600; // navigation rail from here
  static const double expanded = 840; // 2–3 columns from here
  static const double desktop = 1200; // sidebar on web from here
}
