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

  /// Phones shorter than this (iPhone SE) get the compact Home.
  static const double compactHeight = 700;

  /// From this height (at normal text size) Home keeps its countdown fixed.
  static const double fixedCountdownHeight = 600;
}

/// Fixed component sizes from the designs.
abstract final class AppSizes {
  /// Single-column flows (onboarding, sheets) stay this wide on tablets/web.
  static const double formMaxWidth = 480;

  /// Single-column content pages (Home, timetable) on wide screens.
  static const double columnMaxWidth = 640;

  /// Multi-column content on tablets and web.
  static const double contentMaxWidth = 1160;

  /// Web sidebar (the extended navigation rail).
  static const double sidebarWidth = 240;

  /// The "next" pill and other small badges.
  static const double badgeHeight = 20;

  /// Big icon tile at the top of a flow step.
  static const double heroIcon = 88;
  static const double heroIconGlyph = 44;

  /// Letter tile and icon circles inside list rows.
  static const double rowIcon = 44;

  /// Progress dots: the current step is a pill.
  static const double stepDot = 8;
  static const double stepDotActive = 24;

  /// List rows: a plain option, and a two-line choice with an icon tile.
  static const double listRow = 52;
  static const double listRowTall = 60;

  /// Number tile in Quran lists.
  static const double numberTile = 36;
  static const double choiceRow = 72;

  /// Progress ring (Khatm today) and bars.
  static const double progressRing = 168;
  static const double progressRingStroke = 14;
  static const double progressBar = 8;

  /// One day in a 30-day grid.
  static const double dayCell = 22;

  /// One juz in the Group Khatm grid (at normal text size).
  static const double juzCell = 56;

  /// One night in the last-ten-nights strip.
  static const double nightCell = 32;

  /// One day in the tracker's week strip.
  static const double dayChip = 56;

  /// Tasbih counter: outer ring and its stroke.
  static const double tasbihRing = 260;
  static const double tasbihRingStroke = 10;

  /// Qibla compass dial and the Kaaba marker on its rim.
  static const double qiblaDial = 300;
  static const double kaabaMarker = 22;

  /// Small coloured bullet in lists.
  static const double bullet = 10;
}
