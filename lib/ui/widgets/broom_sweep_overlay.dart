import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Full-screen non-blocking overlay that animates a Hero 3D-cartoon Blue & Yellow Brush
/// flying from the Broom booster button up to the waiting holes row, sweeping back and
/// forth in sync with the 2.26s broom audio while kicking up soft dust puffs and leaving
/// crisp white 4-point diamond sparkles over every cleaned hole.
class BroomSweepOverlay extends StatelessWidget {
  final Animation<double> progress;
  final Offset startPos;
  final Offset rowLeftPos;
  final Offset rowRightPos;
  final int holeCount;

  const BroomSweepOverlay({
    super.key,
    required this.progress,
    required this.startPos,
    required this.rowLeftPos,
    required this.rowRightPos,
    required this.holeCount,
  });

  /// Exact progress threshold at which the bristles cross waiting hole [index]
  /// on the initial left-to-right sweep pass.
  static double holeSweepThreshold(int index, int totalHoles) {
    final frac = totalHoles <= 1 ? 0.5 : (index / (totalHoles - 1));
    return 0.12 + frac * 0.22;
  }

  /// True once the brush bristles have swept across waiting hole [index].
  static bool isHoleSwept(int index, int totalHoles, double t) =>
      t >= holeSweepThreshold(index, totalHoles);

  /// Smooth shrink scale (1.0 -> 0.0) for a waiting screw as bristles sweep over it.
  static double holeScrewScale(int index, int totalHoles, double t) {
    final th = holeSweepThreshold(index, totalHoles);
    if (t <= th - 0.03) return 1.0;
    if (t >= th + 0.03) return 0.0;
    final p = ((t - (th - 0.03)) / 0.06).clamp(0.0, 1.0);
    return (1.0 - Curves.easeInBack.transform(p)).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          return CustomPaint(
            key: const Key('broom_sweep_overlay_paint'),
            size: Size.infinite,
            painter: _BroomOverlayPainter(
              t: progress.value.clamp(0.0, 1.0),
              startPos: startPos,
              rowLeftPos: rowLeftPos,
              rowRightPos: rowRightPos,
              holeCount: holeCount,
            ),
          );
        },
      ),
    );
  }
}

class _BroomOverlayPainter extends CustomPainter {
  final double t;
  final Offset startPos;
  final Offset rowLeftPos;
  final Offset rowRightPos;
  final int holeCount;

  _BroomOverlayPainter({
    required this.t,
    required this.startPos,
    required this.rowLeftPos,
    required this.rowRightPos,
    required this.holeCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final sweepStart = Offset(rowLeftPos.dx - 16, rowLeftPos.dy - 4);
    final sweepEnd = Offset(rowRightPos.dx + 32, rowRightPos.dy - 8);

    Offset bristlePos;
    double scale;
    double tilt;
    double opacity = 1.0;
    double sweepDirection = 1.0; // +1 right, -1 left

    if (t < 0.11) {
      // Phase 1 (0.00s - 0.25s): Fly-up curved arc from bottom-right Broom button -> left hole
      final p = Curves.easeOutCubic.transform(t / 0.11);
      final control = Offset(
        (startPos.dx + sweepStart.dx) * 0.5 + 48,
        (startPos.dy + sweepStart.dy) * 0.48,
      );
      final inv = 1.0 - p;
      bristlePos = Offset(
        inv * inv * startPos.dx + 2 * inv * p * control.dx + p * p * sweepStart.dx,
        inv * inv * startPos.dy + 2 * inv * p * control.dy + p * p * sweepStart.dy,
      );
      scale = 0.45 + 0.55 * p;
      tilt = 0.55 * (1.0 - p) - 0.26 * p;
    } else if (t < 0.82) {
      // Phase 2 (0.25s - 1.85s): 3 rhythmic back-and-forth sweeping passes across the holes row
      final p = (t - 0.11) / 0.71;
      double spanFrac;
      if (p < 0.35) {
        // Pass 1: Left -> Right (sweeps screws away one-by-one!)
        spanFrac = Curves.easeInOutSine.transform(p / 0.35);
        sweepDirection = 1.0;
      } else if (p < 0.68) {
        // Pass 2: Right -> Left (polish pass)
        spanFrac = 1.0 - Curves.easeInOutSine.transform((p - 0.35) / 0.33);
        sweepDirection = -1.0;
      } else {
        // Pass 3: Left -> Right (finishes at iconic right-side pose from screenshot!)
        spanFrac = Curves.easeInOutSine.transform((p - 0.68) / 0.32);
        sweepDirection = 1.0;
      }

      final bobY = math.sin(p * math.pi * 6) * 4.5;
      bristlePos = Offset(
        sweepStart.dx + (sweepEnd.dx - sweepStart.dx) * spanFrac,
        sweepStart.dy + (sweepEnd.dy - sweepStart.dy) * spanFrac + bobY,
      );
      scale = 1.0 + math.sin(p * math.pi * 6) * 0.03;
      // Handle leans dynamically into each brush stroke
      tilt = (sweepDirection > 0 ? 0.28 : -0.26) + math.sin(p * math.pi * 6) * 0.08;
    } else if (t < 0.91) {
      // Phase 3 (1.85s - 2.05s): Final polish flourish on right side (matching screenshot!)
      final p = Curves.easeOutBack.transform((t - 0.82) / 0.09);
      bristlePos = Offset(sweepEnd.dx + 6 * p, sweepEnd.dy - 8 * p);
      scale = 1.04 - 0.04 * p;
      tilt = 0.28 + 0.10 * p;
    } else {
      // Phase 4 (2.05s - 2.25s): Clean scale-down & fade-out exit
      final p = Curves.easeIn.transform((t - 0.91) / 0.09);
      bristlePos = Offset(sweepEnd.dx + 6 + 22 * p, sweepEnd.dy - 8 - 18 * p);
      scale = (1.0 - 0.55 * p).clamp(0.1, 1.0);
      tilt = 0.38 + 0.18 * p;
      opacity = (1.0 - p).clamp(0.0, 1.0);
    }

    // 1. Draw Crisp White 4-Point Clean Sparkles twinkling over swept holes (screenshot match!)
    if (t >= 0.14 && t <= 0.96) {
      _drawCleanHoleSparkles(canvas, t);
    }

    // 2. Draw Soft Sweeping Dust Puffs trailing behind bristles during active sweep
    if (t >= 0.12 && t <= 0.84) {
      _drawSweepDust(canvas, bristlePos, sweepDirection, t);
    }

    // 3. Draw Hero Cartoon Blue-Handle & Yellow-Bristle Brush
    if (opacity > 0.01) {
      _drawHeroBrush(
        canvas,
        bristlePos: bristlePos,
        scale: scale,
        tilt: tilt,
        opacity: opacity,
      );
    }
  }

  void _drawCleanHoleSparkles(Canvas canvas, double t) {
    final count = math.max(1, holeCount);
    for (int i = 0; i < count; i++) {
      final th = BroomSweepOverlay.holeSweepThreshold(i, count);
      if (t < th) continue;

      final frac = count <= 1 ? 0.5 : (i / (count - 1));
      final holeCenter = Offset(
        rowLeftPos.dx + (rowRightPos.dx - rowLeftPos.dx) * frac,
        rowLeftPos.dy + (rowRightPos.dy - rowLeftPos.dy) * frac,
      );

      // Gentle twinkle cycle after hole is cleaned
      final age = t - th;
      final twinkle = (0.5 + 0.5 * math.sin(age * 16.0 + i * 1.4)).clamp(0.0, 1.0);
      final fadeOut = t > 0.82 ? ((0.96 - t) / 0.14).clamp(0.0, 1.0) : 1.0;
      final alpha = (0.35 + 0.65 * twinkle) * fadeOut;

      final starOffset = Offset(
        holeCenter.dx + (i.isEven ? 7.0 : -7.0),
        holeCenter.dy + (i.isEven ? -8.0 : 6.0),
      );
      final r = (5.0 + 3.5 * twinkle) * fadeOut;
      if (r > 0.5) {
        _drawFourPointStar(
          canvas,
          starOffset,
          r,
          Colors.white.withValues(alpha: alpha),
        );
      }
    }
  }

  void _drawSweepDust(Canvas canvas, Offset bristlePos, double dir, double t) {
    for (int i = 0; i < 6; i++) {
      final phase = ((t * 7.5 + i * 0.21) % 1.0);
      final alpha = (1.0 - phase) * 0.65;
      final dx = -dir * (10.0 + phase * 32.0) + math.sin(i * 2.1) * 6.0;
      final dy = -4.0 - phase * 14.0 + (i % 3) * 4.0;
      final r = (4.5 - phase * 2.4).clamp(1.0, 5.0);
      canvas.drawCircle(
        Offset(bristlePos.dx + dx, bristlePos.dy + dy),
        r,
        Paint()..color = const Color(0xFFFFF8E1).withValues(alpha: alpha),
      );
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

  /// Draws the Hero 3D-Cartoon Blue-Handle & Yellow-Bristle Brush anchored at the
  /// bottom-center of its bristles (0, 0). Matches the uploaded reference screenshot!
  void _drawHeroBrush(
    Canvas canvas, {
    required Offset bristlePos,
    required double scale,
    required double tilt,
    required double opacity,
  }) {
    canvas.save();
    canvas.translate(bristlePos.dx, bristlePos.dy);
    canvas.rotate(tilt);
    canvas.scale(scale);

    final outline = Paint()
      ..color = AppTheme.outlineDark.withValues(alpha: 0.85 * opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    // 1. Soft drop shadow beneath bristles
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(4, 3), width: 78, height: 14),
      Paint()..color = Colors.black.withValues(alpha: 0.14 * opacity),
    );

    // 2. Golden-Yellow Fanned Bristles (y = -32 .. 0)
    final bristlePath = Path()
      ..moveTo(-29, -31)
      ..lineTo(29, -31)
      ..lineTo(42, -2)
      ..quadraticBezierTo(0, 4, -42, -2)
      ..close();
    canvas.drawPath(
      bristlePath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFFFDE59).withValues(alpha: opacity),
            const Color(0xFFF6B91D).withValues(alpha: opacity),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(const Rect.fromLTWH(-42, -32, 84, 36)),
    );

    // Warm Orange-Red Bottom Bristle Trim Band (exact screenshot look!)
    final trimPath = Path()
      ..moveTo(-39, -9)
      ..quadraticBezierTo(0, -4, 39, -9)
      ..lineTo(42, -2)
      ..quadraticBezierTo(0, 4, -42, -2)
      ..close();
    canvas.drawPath(
      trimPath,
      Paint()..color = const Color(0xFFE85D1A).withValues(alpha: opacity),
    );

    // Crisp bristle groove notches
    final notchPaint = Paint()
      ..color = const Color(0xFFC45B12).withValues(alpha: 0.75 * opacity)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-16, -24), const Offset(-20, -2), notchPaint);
    canvas.drawLine(const Offset(0, -24), const Offset(0, -1), notchPaint);
    canvas.drawLine(const Offset(16, -24), const Offset(20, -2), notchPaint);
    canvas.drawPath(bristlePath, outline..strokeWidth = 2.2);

    // 3. Curved Sky-Blue Brush Cap (y = -50 .. -28)
    final capPath = Path()
      ..moveTo(-33, -29)
      ..quadraticBezierTo(-31, -49, 0, -50)
      ..quadraticBezierTo(31, -49, 33, -29)
      ..quadraticBezierTo(0, -24, -33, -29)
      ..close();
    canvas.drawPath(
      capPath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF47B5FF).withValues(alpha: opacity),
            const Color(0xFF177BE0).withValues(alpha: opacity),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(const Rect.fromLTWH(-34, -52, 68, 28)),
    );
    // Specular sheen arc on blue cap
    canvas.drawArc(
      const Rect.fromLTWH(-24, -46, 36, 18),
      -math.pi * 0.85,
      math.pi * 0.55,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.42 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(capPath, outline..strokeWidth = 2.3);

    // 4. Tapered Glossy Blue Handle (y = -88 .. -44)
    final handlePath = Path()
      ..moveTo(-7, -46)
      ..lineTo(-9.5, -80)
      ..quadraticBezierTo(0, -91, 9.5, -80)
      ..lineTo(7, -46)
      ..close();
    canvas.drawPath(
      handlePath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF39A7FF).withValues(alpha: opacity),
            const Color(0xFF1368C8).withValues(alpha: opacity),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(const Rect.fromLTWH(-10, -90, 20, 46)),
    );
    // Handle highlight stripe
    canvas.drawLine(
      const Offset(-3.5, -78),
      const Offset(-2.5, -52),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.40 * opacity)
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(handlePath, outline..strokeWidth = 2.3);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BroomOverlayPainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.startPos != startPos ||
      oldDelegate.rowLeftPos != rowLeftPos ||
      oldDelegate.rowRightPos != rowRightPos ||
      oldDelegate.holeCount != holeCount;
}
