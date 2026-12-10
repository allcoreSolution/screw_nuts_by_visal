import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Full-screen non-blocking overlay that animates a Hero 3D-cartoon Claw Hammer
/// flying from the Hammer booster button to the targeted glass plate, winding up,
/// swinging down to smash the plate with radial white impact lines & shockwave,
/// recoiling, and exiting cleanly.
class HammerSmashOverlay extends StatelessWidget {
  final Animation<double> progress;
  final Offset startPos;
  final Offset targetPos;

  const HammerSmashOverlay({
    super.key,
    required this.progress,
    required this.startPos,
    required this.targetPos,
  });

  /// Normalized progress [0..1] when the hammer head strikes the glass plate.
  static const double impactT = 0.52;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          return CustomPaint(
            key: const Key('hammer_smash_overlay_paint'),
            size: Size.infinite,
            painter: _HammerOverlayPainter(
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

class _HammerOverlayPainter extends CustomPainter {
  final double t;
  final Offset startPos;
  final Offset targetPos;

  _HammerOverlayPainter({
    required this.t,
    required this.startPos,
    required this.targetPos,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Handle pivot rests slightly right & below the strike target so the curved
    // blue-steel claw head slams dead-center onto targetPos at angle ~ -0.45 rad!
    final strikePivot = Offset(targetPos.dx + 44, targetPos.dy + 56);

    Offset pivotPos;
    double scale;
    double angle;
    double opacity = 1.0;

    if (t < 0.23) {
      // Phase 1 (0.00 - 0.23): Fly-in curved arc from bottom Hammer button -> strikePivot
      final p = Curves.easeOutCubic.transform(t / 0.23);
      final control = Offset(
        math.max(startPos.dx, strikePivot.dx) + 46,
        (startPos.dy + strikePivot.dy) * 0.52,
      );
      final inv = 1.0 - p;
      pivotPos = Offset(
        inv * inv * startPos.dx + 2 * inv * p * control.dx + p * p * strikePivot.dx,
        inv * inv * startPos.dy + 2 * inv * p * control.dy + p * p * strikePivot.dy,
      );
      scale = 0.42 + 0.58 * p;
      angle = -0.55 * (1.0 - p) + 0.08 * p;
    } else if (t < 0.42) {
      // Phase 2 (0.23 - 0.42): Dramatic wind-up / backswing clockwise
      final p = Curves.easeInOutCubic.transform((t - 0.23) / 0.19);
      pivotPos = Offset(strikePivot.dx + 8 * p, strikePivot.dy - 6 * p);
      scale = 1.0 + 0.06 * p;
      angle = 0.08 + 0.72 * p; // winds back to +0.80 rad
    } else if (t < 0.54) {
      // Phase 3 (0.42 - 0.54): Fast power strike slam onto targetPos!
      final p = Curves.easeInQuart.transform((t - 0.42) / 0.12);
      pivotPos = Offset(strikePivot.dx + 8 * (1.0 - p), strikePivot.dy - 6 * (1.0 - p));
      scale = 1.06 - 0.04 * p;
      angle = 0.80 - 1.28 * p; // slams to -0.48 rad
    } else if (t < 0.74) {
      // Phase 4 (0.54 - 0.74): Weighty recoil bounce
      final p = Curves.easeOutBack.transform((t - 0.54) / 0.20);
      pivotPos = Offset(strikePivot.dx + 6 * p, strikePivot.dy + 4 * p);
      scale = 1.02 - 0.02 * p;
      angle = -0.48 + 0.34 * p; // recoils to -0.14 rad
    } else {
      // Phase 5 (0.74 - 1.00): Clean scale-down & fade-out exit
      final p = Curves.easeIn.transform((t - 0.74) / 0.26);
      pivotPos = Offset(strikePivot.dx + 6 + 22 * p, strikePivot.dy + 4 + 18 * p);
      scale = (1.0 - 0.55 * p).clamp(0.1, 1.0);
      angle = -0.14 + 0.32 * p;
      opacity = (1.0 - p).clamp(0.0, 1.0);
    }

    // 1. Draw Crisp White Impact Rays & Shockwave Ring at exact strike moment!
    if (t >= 0.48 && t <= 0.80) {
      _drawImpactBurst(canvas, targetPos, (t - 0.48) / 0.32);
    }

    // 2. Draw Hero Cartoon Claw Hammer matching reference screenshot
    if (opacity > 0.01) {
      _drawHeroClawHammer(
        canvas,
        pivotPos: pivotPos,
        scale: scale,
        angle: angle,
        opacity: opacity,
      );
    }
  }

  void _drawImpactBurst(Canvas canvas, Offset center, double p) {
    final clamped = p.clamp(0.0, 1.0);
    final alpha = (1.0 - clamped).clamp(0.0, 1.0);

    // Expanding shockwave ring
    final ringR = 14.0 + Curves.easeOut.transform(clamped) * 52.0;
    canvas.drawCircle(
      center,
      ringR,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha * 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2 * (1.0 - clamped * 0.7),
    );

    // Crisp white radial impact lines (matching screenshot's radial strike lines)
    const rayAngles = [
      -2.65,
      -2.10,
      -1.50,
      -0.95,
      -0.35,
      0.30,
      1.05,
      1.95,
      2.60,
    ];
    final rayPaint = Paint()
      ..color = Colors.white.withValues(alpha: alpha * 0.96)
      ..strokeWidth = 3.2 * (1.0 - clamped * 0.5)
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < rayAngles.length; i++) {
      final a = rayAngles[i];
      final inner = 16.0 + clamped * 22.0;
      final len = (i.isEven ? 26.0 : 18.0) * (1.0 - clamped * 0.35);
      final p1 = Offset(center.dx + math.cos(a) * inner, center.dy + math.sin(a) * inner);
      final p2 = Offset(
        center.dx + math.cos(a) * (inner + len),
        center.dy + math.sin(a) * (inner + len),
      );
      canvas.drawLine(p1, p2, rayPaint);
    }

    // Bright impact center flash on first few frames
    if (clamped < 0.35) {
      final flashAlpha = (1.0 - clamped / 0.35) * 0.75;
      canvas.drawCircle(
        center,
        24.0 * (1.0 + clamped),
        Paint()..color = const Color(0xFFFFF8DC).withValues(alpha: flashAlpha),
      );
    }
  }

  /// Draws the Hero 3D-Cartoon Claw Hammer with its handle grip anchored at (0, 0)
  /// and curved steel-blue head extending upward to y ~ -88.
  /// Matches the uploaded screenshot: steel-blue curved claw head, warm orange neck,
  /// chunky dark charcoal rubber grip, and rounded orange butt-cap.
  void _drawHeroClawHammer(
    Canvas canvas, {
    required Offset pivotPos,
    required double scale,
    required double angle,
    required double opacity,
  }) {
    canvas.save();
    canvas.translate(pivotPos.dx, pivotPos.dy);
    canvas.rotate(angle);
    canvas.scale(scale);

    final outline = Paint()
      ..color = AppTheme.outlineDark.withValues(alpha: 0.88 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // 1. Soft drop shadow
    canvas.save();
    canvas.translate(5, 7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-13, -70, 26, 94),
        const Radius.circular(12),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.13 * opacity),
    );
    canvas.restore();

    // 2. Warm Orange Wooden Handle Neck & Bottom Pommel
    final handleRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-10.5, -72, 21, 96),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      handleRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFFF9A36).withValues(alpha: opacity),
            const Color(0xFFE06D16).withValues(alpha: opacity),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(handleRect.outerRect),
    );
    // Orange neck highlight
    canvas.drawLine(
      const Offset(-4.5, -62),
      const Offset(-4.5, -24),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35 * opacity)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRRect(handleRect, outline..strokeWidth = 2.4);

    // 3. Chunky Dark Charcoal Rubberized Grip Sleeve (lower half of handle)
    final gripRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-13.0, -24, 26, 38),
      const Radius.circular(8.5),
    );
    canvas.drawRRect(
      gripRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF3E4552).withValues(alpha: opacity),
            const Color(0xFF232830).withValues(alpha: opacity),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(gripRect.outerRect),
    );
    // Subtle grip highlight
    canvas.drawLine(
      const Offset(-7.0, -18),
      const Offset(-7.0, 8),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18 * opacity)
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRRect(gripRect, outline..strokeWidth = 2.4);

    // 4. Steel-Blue Curved Claw Hammer Head (striking face on LEFT, curved claw on RIGHT)
    final headPath = Path()
      // Left flat/slightly rounded striking face
      ..moveTo(-36, -86)
      ..quadraticBezierTo(-41, -74, -35, -61)
      ..lineTo(-22, -62)
      ..quadraticBezierTo(-16, -64, -12, -60)
      // Collar over orange neck
      ..lineTo(14, -60)
      ..quadraticBezierTo(20, -64, 26, -54)
      // Curved claw tip sweeping right-down (matching screenshot!)
      ..quadraticBezierTo(34, -44, 42, -48)
      ..quadraticBezierTo(45, -66, 32, -82)
      ..quadraticBezierTo(18, -96, -8, -94)
      ..quadraticBezierTo(-24, -93, -36, -86)
      ..close();

    canvas.drawPath(
      headPath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF8CC4DE).withValues(alpha: opacity),
            const Color(0xFF5D9CB9).withValues(alpha: opacity),
            const Color(0xFF477D99).withValues(alpha: opacity),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(const Rect.fromLTWH(-42, -98, 90, 56)),
    );

    // Metallic striking face cap bevel on the left
    final faceRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-40, -86, 10, 26),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      faceRect,
      Paint()..color = const Color(0xFFB8DFEF).withValues(alpha: 0.9 * opacity),
    );
    canvas.drawRRect(faceRect, outline..strokeWidth = 2.0);

    // Glossy top sheen curve across the steel head
    final sheenPath = Path()
      ..moveTo(-22, -88)
      ..quadraticBezierTo(4, -91, 24, -77);
    canvas.drawPath(
      sheenPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );

    // Outer steel head outline
    canvas.drawPath(headPath, outline..strokeWidth = 2.6);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HammerOverlayPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.startPos != startPos ||
      oldDelegate.targetPos != targetPos;
}
