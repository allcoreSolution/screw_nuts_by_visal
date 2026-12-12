import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'box_celebration_overlay.dart';

/// Lightweight 60 FPS animated 3D floating backdrop for the Home Page
/// featuring soft sunburst rays, extruded 3D hex nuts, glossy 3D metallic bolts,
/// and 3D faceted golden stars gently bobbing with subtle depth.
class Floating3DBackdrop extends StatelessWidget {
  final Animation<double> animation;

  const Floating3DBackdrop({super.key, required this.animation});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (_, _) => CustomPaint(
          painter: _Floating3DBackdropPainter(phase: animation.value),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _Floating3DBackdropPainter extends CustomPainter {
  final double phase;

  const _Floating3DBackdropPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    // 1. Subtle soft radial sunburst rays centered behind the hero logo
    final sunCenter = Offset(size.width * 0.5, size.height * 0.30);
    final sunR = math.max(size.width, size.height) * 0.72;
    canvas.save();
    canvas.translate(sunCenter.dx, sunCenter.dy);
    canvas.rotate(phase * 0.14);
    const rayCount = 12;
    final rayPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.24),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: sunR));
    for (int i = 0; i < rayCount; i++) {
      final a0 = i * (2 * math.pi / rayCount);
      final a1 = a0 + (math.pi / rayCount) * 0.55;
      final p = Path()
        ..moveTo(0, 0)
        ..lineTo(math.cos(a0) * sunR, math.sin(a0) * sunR)
        ..lineTo(math.cos(a1) * sunR, math.sin(a1) * sunR)
        ..close();
      canvas.drawPath(p, rayPaint);
    }
    canvas.restore();

    final bobA = math.sin(phase * math.pi * 2) * 7.0;
    final bobB = math.cos(phase * math.pi * 2) * 6.0;

    // 2. Floating 3D Hex Nuts (extruded colorful workshop nuts)
    _draw3DHexNut(
      canvas,
      Offset(size.width * 0.13, size.height * 0.19 + bobA),
      21,
      const Color(0xFF4CA8FF),
      const Color(0xFF1864C4),
      -0.28 + phase * 0.12,
    );
    _draw3DHexNut(
      canvas,
      Offset(size.width * 0.87, size.height * 0.23 - bobB),
      19,
      const Color(0xFFFF6B7A),
      const Color(0xFFC21D37),
      0.34 - phase * 0.10,
    );
    _draw3DHexNut(
      canvas,
      Offset(size.width * 0.14, size.height * 0.58 - bobB * 0.9),
      17,
      const Color(0xFFFFD43B),
      const Color(0xFFC77D00),
      0.18 + phase * 0.08,
    );
    _draw3DHexNut(
      canvas,
      Offset(size.width * 0.88, size.height * 0.54 + bobA * 0.8),
      16,
      const Color(0xFF56D46B),
      const Color(0xFF1C8436),
      -0.22 - phase * 0.09,
    );

    // 3. Floating 3D Metallic Screw Heads
    _draw3DFloatingScrew(
      canvas,
      Offset(size.width * 0.84, size.height * 0.39 + bobA * 0.7),
      15,
      const Color(0xFFA77BFF),
      const Color(0xFF5D29C2),
    );
    _draw3DFloatingScrew(
      canvas,
      Offset(size.width * 0.16, size.height * 0.37 - bobA * 0.6),
      14,
      const Color(0xFF5AD2F4),
      const Color(0xFF167CA6),
    );

    // 4. Floating 3D Faceted Golden Stars
    paintGlossyGoldenStar(
      canvas,
      Offset(size.width * 0.22, size.height * 0.27 + bobB * 0.7),
      11.5,
      rotation: -0.22 + phase * 0.15,
      opacity: 0.88,
    );
    paintGlossyGoldenStar(
      canvas,
      Offset(size.width * 0.78, size.height * 0.16 + bobA * 0.6),
      10.0,
      rotation: 0.28 - phase * 0.15,
      opacity: 0.86,
    );
    paintGlossyGoldenStar(
      canvas,
      Offset(size.width * 0.82, size.height * 0.65 - bobA * 0.5),
      9.5,
      rotation: 0.12 + phase * 0.12,
      opacity: 0.82,
    );
  }

  void _draw3DHexNut(
    Canvas canvas,
    Offset center,
    double radius,
    Color topColor,
    Color sideColor,
    double angle,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    Path hex(double r, {double dy = 0}) {
      final p = Path();
      for (int i = 0; i < 6; i++) {
        final a = i * math.pi / 3 - math.pi / 6;
        final x = math.cos(a) * r;
        final y = math.sin(a) * r + dy;
        if (i == 0) {
          p.moveTo(x, y);
        } else {
          p.lineTo(x, y);
        }
      }
      p.close();
      return p;
    }

    final depth = radius * 0.28;

    // Soft ambient shadow
    canvas.drawPath(
      hex(radius, dy: depth + 3.5),
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );

    // 3D Extruded lower wall
    canvas.drawPath(
      hex(radius, dy: depth),
      Paint()..color = sideColor.withValues(alpha: 0.90),
    );

    // Top bright glossy hex face
    final topFace = hex(radius);
    canvas.drawPath(
      topFace,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(topColor, Colors.white, 0.30)!,
            topColor,
            Color.lerp(topColor, sideColor, 0.25)!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius)),
    );

    // Inner threaded hole with 3D inner lip
    final holeR = radius * 0.44;
    canvas.drawCircle(
      Offset(0, depth * 0.25),
      holeR,
      Paint()..color = sideColor.withValues(alpha: 0.82),
    );
    canvas.drawCircle(
      Offset.zero,
      holeR * 0.84,
      Paint()..color = Colors.white.withValues(alpha: 0.38),
    );

    // Crisp rim outline
    canvas.drawPath(
      topFace,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = sideColor.withValues(alpha: 0.85),
    );

    canvas.restore();
  }

  void _draw3DFloatingScrew(
    Canvas canvas,
    Offset center,
    double r,
    Color fill,
    Color darkRim,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);

    // Soft shadow + 3D bottom dome thickness
    canvas.drawCircle(
      Offset(0, r * 0.30),
      r,
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );
    canvas.drawCircle(
      Offset(0, r * 0.18),
      r,
      Paint()..color = darkRim.withValues(alpha: 0.92),
    );

    // Spherical 3D dome head
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.40),
          radius: 0.95,
          colors: [
            Color.lerp(fill, Colors.white, 0.45)!,
            fill,
            darkRim,
          ],
          stops: const [0.0, 0.58, 1.0],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );

    // Glossy specular dot
    canvas.drawCircle(
      Offset(-r * 0.30, -r * 0.34),
      r * 0.22,
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );

    // Cross recess (+)
    final arm = r * 0.48;
    final slotPaint = Paint()
      ..color = darkRim.withValues(alpha: 0.95)
      ..strokeWidth = r * 0.26
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(-arm, 0), Offset(arm, 0), slotPaint);
    canvas.drawLine(Offset(0, -arm), Offset(0, arm), slotPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _Floating3DBackdropPainter old) => old.phase != phase;
}
