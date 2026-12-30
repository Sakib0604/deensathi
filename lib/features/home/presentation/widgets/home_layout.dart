import 'dart:math' as math;

import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:flutter/widgets.dart';

/// How Home is laid out, chosen by window size only (never by platform).
enum HomeLayout {
  /// Short phones (iPhone SE): tighter header and countdown.
  compact,

  /// One column.
  phone,

  /// Two columns, beside the navigation rail or sidebar.
  wide;

  /// [textScale] is the system text size (2 = 200%): larger text needs a
  /// wider window before two columns fit.
  static HomeLayout of(Size window, {double textScale = 1}) {
    if (window.width >= AppBreakpoints.medium * math.max(1, textScale)) {
      return wide;
    }
    final isPhone = window.width < AppBreakpoints.medium;
    return isPhone && window.height < AppBreakpoints.compactHeight
        ? compact
        : phone;
  }
}
