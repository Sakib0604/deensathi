import 'dart:math' as math;

import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

/// Compass dial with the Kaaba on its rim and a needle pointing at it.
/// The dial turns by −[heading] so its north matches the earth's; with no
/// compass ([heading] null) north stays at the top. Scales down to fit.
class QiblaCompass extends StatelessWidget {
  const QiblaCompass({
    super.key,
    required this.bearing,
    required this.heading,
    required this.semanticLabel,
  });

  /// Qibla, degrees clockwise from north.
  final double bearing;
  final double? heading;
  final String semanticLabel;

  static const double _size = AppSizes.qiblaDial;
  // Inside the tick ring, clear of the Kaaba marker.
  static const double _letterRadius = _size / 2 - 44;
  static const double _kaabaRadius = _size / 2 - 7 - AppSizes.kaabaMarker / 2;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final turn = -(heading ?? 0) * math.pi / 180;
    final qibla = bearing * math.pi / 180;

    Widget at(double angle, double radius, Widget child) => Transform.translate(
      offset: Offset(radius * math.sin(angle), -radius * math.cos(angle)),
      // Upright on screen whatever the dial's rotation.
      child: Transform.rotate(angle: -turn, child: child),
    );

    final letters = [
      (0.0, l10n.compassN, AppColors.danger),
      (90.0, l10n.compassE, AppColors.inkMuted),
      (180.0, l10n.compassS, AppColors.inkMuted),
      (270.0, l10n.compassW, AppColors.inkMuted),
    ];

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox.square(
          dimension: _size,
          child: Transform.rotate(
            angle: turn,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const CustomPaint(
                  size: Size.square(_size),
                  painter: _DialPainter(),
                ),
                for (final (deg, text, color) in letters)
                  at(
                    deg * math.pi / 180,
                    _letterRadius,
                    AppText.section(text, color: color),
                  ),
                at(qibla, _kaabaRadius, const _KaabaMarker()),
                Transform.rotate(
                  angle: qibla,
                  child: const CustomPaint(
                    size: Size.square(_size),
                    painter: _NeedlePainter(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small black cube with a gold band, as in the design.
class _KaabaMarker extends StatelessWidget {
  const _KaabaMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.kaabaMarker,
      height: AppSizes.kaabaMarker,
      decoration: const BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.all(Radius.circular(3)),
      ),
      alignment: const Alignment(0, -0.45),
      child: Container(height: 4, color: AppColors.accent),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas
      ..drawCircle(c, r - 2, Paint()..color = AppColors.surface)
      ..drawCircle(
        c,
        r - 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.outline,
      );
    // A tick every 5°.
    final tick = Paint()
      ..color = AppColors.disabled
      ..strokeWidth = 1.5;
    for (var deg = 0; deg < 360; deg += 5) {
      final a = deg * math.pi / 180;
      final dir = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(c + dir * (r - 22), c + dir * (r - 14), tick);
    }
    canvas
      ..drawCircle(c, r * 0.64, Paint()..color = AppColors.background)
      ..drawCircle(
        c,
        r * 0.64,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.divider,
      );
  }

  @override
  bool shouldRepaint(_DialPainter oldDelegate) => false;
}

/// Needle pointing up (the painter is rotated to the Qibla).
class _NeedlePainter extends CustomPainter {
  const _NeedlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    Path half(double tip, double back) => Path()
      ..moveTo(c.dx, c.dy + tip)
      ..lineTo(c.dx + 13, c.dy)
      ..lineTo(c.dx, c.dy + back)
      ..lineTo(c.dx - 13, c.dy)
      ..close();
    canvas
      ..drawPath(half(-(r - 46), -12), Paint()..color = AppColors.primary)
      ..drawPath(half(r - 46, 12), Paint()..color = AppColors.outline)
      ..drawCircle(c, 9, Paint()..color = AppColors.surface)
      ..drawCircle(
        c,
        9,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = AppColors.primary,
      );
  }

  @override
  bool shouldRepaint(_NeedlePainter oldDelegate) => false;
}
