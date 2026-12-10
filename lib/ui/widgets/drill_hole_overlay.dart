import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Full-screen non-blocking overlay that animates a cartoon Red Power Drill
/// flying from the Drill booster button up to the newly added waiting hole,
/// vibrating & spinning its bit with golden sparks while carving the hole.
class DrillHoleOverlay extends StatelessWidget {
  final Animation<double> progress;
  final Offset startPos;
  final Offset targetPos;

  const DrillHoleOverlay({
    super.key,
    required this.progress,
    required this.startPos,
    required this.targetPos,
  });

  /// Returns the carve-in scale (0..1.14..1.0) for the waiting hole being drilled,
  /// synchronized to the 1.70s drill audio (whir 0.24s..1.28s, pop beat ~1.30s..1.50s).
  static double holeCarveScale(double t) {
    if (t < 0.14) return 0.0;
    if (t < 0.75) {
      final p = ((t - 0.14) / 0.61).clamp(0.0, 1.0);
      return Curves.easeOut.transform(p) * 1.14;
    }
    if (t < 0.88) {
      final p = ((t - 0.75) / 0.13).clamp(0.0, 1.0);
      return 1.14 - 0.14 * Curves.easeInOut.transform(p);
    }
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          return CustomPaint(
            key: const Key('drill_hole_overlay_paint'),
            size: Size.infinite,
            painter: _DrillOverlayPainter(
              t: progress.value.clamp(0.0, 1.0),
              startPos: startPos,
              targetPos: targetPos,
            ),
          );
        },
      ),
    );
  }
}

class _DrillOverlayPainter extends CustomPainter {
  final double t;
  final Offset startPos;
  final Offset targetPos;

  _DrillOverlayPainter({
    required this.t,
    required this.startPos,
    required this.targetPos,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Compute drill tip position, scale, tilt, spin, and opacity across 4 phases
    Offset tipPos;
    double scale;
    double tilt;
    double opacity = 1.0;
    double bitSpin = 0.0;
    double drillIntensity = 0.0;

    if (t < 0.14) {
      // Phase 1 (0.00s - 0.24s): Snappy fly-up along a curved arc from button -> new hole
      final p = Curves.easeOutCubic.transform(t / 0.14);
      final control = Offset(
        math.max(startPos.dx, targetPos.dx) + 52,
        (startPos.dy + targetPos.dy) * 0.52,
      );
      final inv = 1.0 - p;
      tipPos = Offset(
        inv * inv * startPos.dx + 2 * inv * p * control.dx + p * p * targetPos.dx,
        inv * inv * startPos.dy + 2 * inv * p * control.dy + p * p * targetPos.dy,
      );
      scale = 0.45 + 0.55 * p;
      tilt = -0.35 * (1.0 - p) + 0.10 * p;
      bitSpin = p * 8.0;
    } else if (t < 0.75) {
      // Phase 2 (0.24s - 1.28s): Active drilling synced to high-RPM drill whirring
      final p = (t - 0.14) / 0.61;
      drillIntensity = math.sin(p * math.pi).clamp(0.30, 1.0);
      final plunge = math.sin(p * math.pi * 8) * 2.8;
      final jitterX = math.sin(t * 175) * 2.3 * drillIntensity;
      final jitterY = math.cos(t * 195) * 1.9 * drillIntensity;
      tipPos = Offset(
        targetPos.dx + jitterX - plunge * 0.6,
        targetPos.dy + jitterY + plunge * 0.25,
      );
      scale = 1.0 + math.sin(p * math.pi * 10) * 0.025;
      tilt = 0.10 + math.sin(t * 150) * 0.045;
      bitSpin = 8.0 + p * 56.0;
    } else if (t < 0.88) {
      // Phase 3 (1.28s - 1.50s): Audio "pop" beat -> recoil pull-back + golden ring pop
      final p = Curves.easeOutBack.transform((t - 0.75) / 0.13);
      tipPos = Offset(targetPos.dx + 16 * p, targetPos.dy + 6 * p);
      scale = 1.0 + 0.04 * (1.0 - p);
      tilt = 0.10 + 0.14 * p;
      bitSpin = 64.0 + p * 6.0;
    } else {
      // Phase 4 (1.50s - 1.70s): Clean fade & scale exit
      final p = Curves.easeIn.transform((t - 0.88) / 0.12);
      tipPos = Offset(targetPos.dx + 16 + 24 * p, targetPos.dy + 6 + 14 * p);
      scale = (1.0 - 0.55 * p).clamp(0.1, 1.0);
      tilt = 0.24 + 0.22 * p;
      opacity = (1.0 - p).clamp(0.0, 1.0);
      bitSpin = 70.0;
    }

    // 2. Draw Golden Sparks & Dust Burst radiating from targetPos during drilling + pop beat
    if (t >= 0.14 && t <= 0.90) {
      _drawDrillingSparks(canvas, targetPos, t);
    }

    // 3. Draw Completion Golden Ring Pop synced to the audio "pop" beat (~1.28s)
    if (t >= 0.74 && t <= 0.94) {
      final rp = ((t - 0.74) / 0.20).clamp(0.0, 1.0);
      final ringR = 10.0 + rp * 22.0;
      final ringAlpha = (1.0 - rp).clamp(0.0, 1.0);
      canvas.drawCircle(
        targetPos,
        ringR,
        Paint()
          ..color = AppTheme.coinGold.withValues(alpha: ringAlpha * 0.92)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4 * (1.0 - rp * 0.6),
      );
    }

    // 4. Draw Hero Red Power Drill anchored precisely at its drill-bit tip!
    if (opacity > 0.01) {
      _drawHeroRedDrill(
        canvas,
        tipPos: tipPos,
        scale: scale,
        tilt: tilt,
        bitSpin: bitSpin,
        opacity: opacity,
      );
    }
  }

  /// Draws deterministic golden sparkles & cream board-dust particles flying from the bit tip.
  void _drawDrillingSparks(Canvas canvas, Offset origin, double t) {
    final drillAge = (t - 0.14).clamp(0.0, 0.78);
    const sparkCount = 16;

    for (int i = 0; i < sparkCount; i++) {
      // Staggered waves so sparks continuously burst across the full drilling whir
      final phaseOffset = (i % 5) * 0.11;
      final localAge = drillAge - phaseOffset;
      if (localAge <= 0) continue;

      final life = (localAge / 0.32).clamp(0.0, 1.0);
      if (life >= 1.0) continue;

      final angle = -math.pi * 0.85 + (i / sparkCount) * math.pi * 2.1 + (i % 3) * 0.22;
      final speed = 26.0 + (i % 5) * 11.0;
      final dx = math.cos(angle) * speed * life;
      final dy = math.sin(angle) * speed * life + 18.0 * life * life;
      final pos = Offset(origin.dx + dx, origin.dy + dy);
      final alpha = (1.0 - life) * 0.95;

      if (i % 3 == 0) {
        // 4-point golden sparkle star (matching screenshot's subtle golden stars)
        final r = (4.2 + (i % 2) * 2.2) * (1.0 - life * 0.45);
        _drawFourPointStar(
          canvas,
          pos,
          r,
          const Color(0xFFFFD859).withValues(alpha: alpha),
        );
      } else {
        // Warm cream/gold dust & spark dot
        final r = (2.6 + (i % 3) * 0.9) * (1.0 - life * 0.5);
        canvas.drawCircle(
          pos,
          r,
          Paint()
            ..color = (i.isEven ? const Color(0xFFFFE066) : const Color(0xFFFDF3D0))
                .withValues(alpha: alpha),
        );
      }
    }
  }

  void _drawFourPointStar(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  /// Draws the hero 3D-cartoon Red Power Drill with its drill-bit tip anchored at (0, 0).
  /// Matches the uploaded reference screenshot: red curved body, metallic grey circular
  /// motor cap, red pistol handle, stepped metallic chuck, and spinning silver drill bit.
  void _drawHeroRedDrill(
    Canvas canvas, {
    required Offset tipPos,
    required double scale,
    required double tilt,
    required double bitSpin,
    required double opacity,
  }) {
    canvas.save();
    canvas.translate(tipPos.dx, tipPos.dy);
    canvas.rotate(tilt);
    canvas.scale(scale);

    const double s = 92.0; // hero drill width in logical pixels
    final outline = Paint()
      ..color = AppTheme.outlineDark.withValues(alpha: 0.85 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // 1. Soft drop shadow beneath drill
    canvas.save();
    canvas.translate(4, 7);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(s * 0.52, s * 0.02), width: s * 0.62, height: s * 0.44),
      Paint()..color = Colors.black.withValues(alpha: 0.14 * opacity),
    );
    canvas.restore();

    // 2. Spinning Silver Drill Bit (tip at 0,0 -> chuck at x = s*0.18)
    final bitRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, -3.5, s * 0.19, 7.0),
      const Radius.circular(3.0),
    );
    canvas.drawRRect(
      bitRect,
      Paint()..color = const Color(0xFFB8C7D1).withValues(alpha: opacity),
    );
    // Animated spiral grooves moving along the bit
    final groovePaint = Paint()
      ..color = const Color(0xFF546470).withValues(alpha: 0.85 * opacity)
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;
    final shift = (bitSpin % 1.0) * 5.0;
    for (double gx = 2.5 + shift; gx < s * 0.17; gx += 5.0) {
      canvas.drawLine(Offset(gx, -2.8), Offset(gx - 2.2, 2.8), groovePaint);
    }
    canvas.drawRRect(bitRect, outline..strokeWidth = 1.8);

    // 3. Stepped Metallic Chuck (x = s*0.16 .. s*0.33)
    final chuckFront = RRect.fromRectAndRadius(
      const Rect.fromLTWH(s * 0.16, -9.5, s * 0.10, 19.0),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(
      chuckFront,
      Paint()..color = const Color(0xFFCBD5E1).withValues(alpha: opacity),
    );
    canvas.drawRRect(chuckFront, outline..strokeWidth = 2.0);

    final chuckBase = RRect.fromRectAndRadius(
      const Rect.fromLTWH(s * 0.24, -14.0, s * 0.11, 28.0),
      const Radius.circular(4.5),
    );
    canvas.drawRRect(
      chuckBase,
      Paint()..color = const Color(0xFF64748B).withValues(alpha: opacity),
    );
    canvas.drawRRect(chuckBase, outline..strokeWidth = 2.1);

    // 4. Red Ergonomic Pistol Handle extending down-right
    final handlePath = Path()
      ..moveTo(s * 0.44, s * 0.14)
      ..lineTo(s * 0.72, s * 0.14)
      ..quadraticBezierTo(s * 0.78, s * 0.42, s * 0.75, s * 0.56)
      ..quadraticBezierTo(s * 0.62, s * 0.62, s * 0.47, s * 0.56)
      ..quadraticBezierTo(s * 0.48, s * 0.36, s * 0.44, s * 0.14)
      ..close();
    canvas.drawPath(
      handlePath,
      Paint()..color = const Color(0xFFD92B45).withValues(alpha: opacity),
    );
    // Handle inner highlight
    canvas.drawPath(
      Path()
        ..moveTo(s * 0.51, s * 0.22)
        ..lineTo(s * 0.57, s * 0.22)
        ..lineTo(s * 0.55, s * 0.50)
        ..lineTo(s * 0.50, s * 0.50)
        ..close(),
      Paint()..color = const Color(0xFFFF5A70).withValues(alpha: 0.45 * opacity),
    );
    canvas.drawPath(handlePath, outline..strokeWidth = 2.2);

    // 5. Main Rounded Red Motor Housing (matching screenshot's bulbous cartoon drill!)
    final bodyRect = RRect.fromRectAndCorners(
      const Rect.fromLTWH(s * 0.30, -24.0, s * 0.56, 48.0),
      topLeft: const Radius.circular(18),
      bottomLeft: const Radius.circular(16),
      topRight: const Radius.circular(24),
      bottomRight: const Radius.circular(24),
    );
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFFF4D62).withValues(alpha: opacity),
            const Color(0xFFE02843).withValues(alpha: opacity),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(bodyRect.outerRect),
    );

    // Glossy top highlight stripe on red body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(s * 0.36, -19.5, s * 0.34, 7.5),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.34 * opacity),
    );

    // Black/dark vent slits near front of red housing
    final ventPaint = Paint()
      ..color = const Color(0xFF4C1D24).withValues(alpha: 0.78 * opacity)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(s * 0.37, -7), const Offset(s * 0.45, -7), ventPaint);
    canvas.drawLine(const Offset(s * 0.37, 0), const Offset(s * 0.45, 0), ventPaint);
    canvas.drawLine(const Offset(s * 0.37, 7), const Offset(s * 0.45, 7), ventPaint);

    canvas.drawRRect(bodyRect, outline..strokeWidth = 2.4);

    // 6. Signature Rear Metallic Grey Motor Ring (distinctive round back cap from screenshot!)
    const capCenter = Offset(s * 0.66, 0);
    canvas.drawCircle(
      capCenter,
      15.5,
      Paint()..color = const Color(0xFF525A66).withValues(alpha: opacity),
    );
    canvas.drawCircle(
      capCenter,
      11.0,
      Paint()..color = const Color(0xFF7B8594).withValues(alpha: opacity),
    );
    canvas.drawCircle(
      capCenter,
      5.2,
      Paint()..color = const Color(0xFF3A414B).withValues(alpha: opacity),
    );
    canvas.drawCircle(capCenter, 15.5, outline..strokeWidth = 2.0);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DrillOverlayPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.startPos != startPos ||
      oldDelegate.targetPos != targetPos;
}
