import 'package:deensathi/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('page transitions: zoom on Android, native slide on iOS and macOS', () {
    final builders = AppTheme.light.pageTransitionsTheme.builders;

    expect(builders[TargetPlatform.android], isA<ZoomPageTransitionsBuilder>());
    for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
      expect(
        '${builders[platform].runtimeType}',
        'CupertinoPageTransitionsBuilder',
      );
    }
  });
}
