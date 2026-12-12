import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Rich 3D Workshop room backdrop for the Levels Screen:
/// royal-blue lit center wall with golden sunburst behind the logo,
/// warm wooden side workshop shelves & tool silhouettes, and a bottom
/// wooden workbench with 3D metallic hex nuts and a steel bolt.
class WorkshopLevelsBackdrop extends StatelessWidget {
  final Widget child;

  const WorkshopLevelsBackdrop({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(
          child: CustomPaint(
            painter: _WorkshopBackdropPainter(),
            child: SizedBox.expand(),
          ),
        ),
        child,
      ],
    );
  }
}

class _WorkshopBackdropPainter extends CustomPainter {
  const _WorkshopBackdropPainter();

  static const double phase = 0.25;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Deep Workshop Royal-Blue Wall Gradient
    final wallPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF144D9C),
          Color(0xFF2875D4),
          Color(0xFF4A9BE8),
          Color(0xFF2A62AE),
        ],
        stops: [0.0, 0.28, 0.68, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, wallPaint);

    // 2. Warm Golden Sunburst Glow behind top OnScrewNuts crest
    final glowCenter = Offset(w * 0.5, h * 0.14);
    final glowR = w * 0.65;
    canvas.drawCircle(
      glowCenter,
      glowR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF0A0).withValues(alpha: 0.45),
            const Color(0xFFFFC13B).withValues(alpha: 0.20),
            const Color(0xFFFFC13B).withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: glowR)),
    );

    // Subtle sunburst rays radiating from logo center
    canvas.save();
    canvas.translate(glowCenter.dx, glowCenter.dy);
    const rayCount = 12;
    final rayPaint = Paint()..color = const Color(0xFFFFF6C2).withValues(alpha: 0.075);
    for (int i = 0; i < rayCount; i++) {
      final a0 = (i / rayCount) * math.pi * 2 + phase * 0.25;
      final a1 = a0 + (math.pi / rayCount) * 0.55;
      final ray = Path()
        ..moveTo(0, 0)
        ..lineTo(math.cos(a0) * glowR * 1.1, math.sin(a0) * glowR * 1.1)
        ..lineTo(math.cos(a1) * glowR * 1.1, math.sin(a1) * glowR * 1.1)
        ..close();
      canvas.drawPath(ray, rayPaint);
    }
    canvas.restore();

    // 3. Soft Left & Right Wooden Workshop Shelving Pillars (depth-of-field vibe)
    _paintSideWorkshopShelves(canvas, size);

    // 4. Bottom Carved Wooden Workbench Tabletop
    final benchTop = h * 0.855;
    final benchRect = Rect.fromLTWH(0, benchTop, w, h - benchTop);
    canvas.drawRect(
      benchRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE5A45C),
            Color(0xFFC97F36),
            Color(0xFF9F5B1F),
          ],
          stops: [0.0, 0.45, 1.0],
        ).createShader(benchRect),
    );
    // Crisp top bevel highlight on wooden bench
    canvas.drawRect(
      Rect.fromLTWH(0, benchTop, w, 4),
      Paint()..color = const Color(0xFFFFD89E).withValues(alpha: 0.72),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, benchTop + 4, w, 2.5),
      Paint()..color = const Color(0xFF6B3A10).withValues(alpha: 0.35),
    );
    // Subtle wood plank grain lines
    final grainPaint = Paint()
      ..color = const Color(0xFF7B4112).withValues(alpha: 0.16)
      ..strokeWidth = 1.6;
    for (int i = 1; i <= 4; i++) {
      final y = benchTop + (h - benchTop) * (i / 5.0);
      canvas.drawLine(Offset(0, y), Offset(w, y + (i.isEven ? 3 : -2)), grainPaint);
    }

    // 5. Foreground 3D Metallic Props on Workbench (Left Hex Nuts & Right Bolt)
    _draw3DHexNut(canvas, Offset(w * 0.055, h * 0.935), 22, -0.18);
    _draw3DHexNut(canvas, Offset(w * 0.02, h * 0.885), 14, 0.25);
    _draw3DHexNut(canvas, Offset(w * 0.975, h * 0.86), 15, -0.30);
    _draw3DWorkbenchBolt(canvas, Offset(w * 0.925, h * 0.95), 24);

    // 6. Subtle Twinkling Golden Workshop Sparkles
    const sparkPoints = [
      Offset(0.14, 0.20),
      Offset(0.86, 0.18),
      Offset(0.11, 0.68),
      Offset(0.89, 0.62),
      Offset(0.16, 0.82),
      Offset(0.85, 0.80),
    ];
    for (int i = 0; i < sparkPoints.length; i++) {
      final p = sparkPoints[i];
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin((phase * math.pi * 2) + i * 1.3));
      _drawSparkle(
        canvas,
        Offset(w * p.dx, h * p.dy),
        5.0 * twinkle,
        const Color(0xFFFFF3A8).withValues(alpha: 0.72 * twinkle),
      );
    }
  }

  void _paintSideWorkshopShelves(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final sideW = w * 0.115;

    final leftWood = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFC2732E).withValues(alpha: 0.72),
          const Color(0xFF9C541A).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, sideW * 1.4, h));

    final rightWood = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerRight,
        end: Alignment.centerLeft,
        colors: [
          const Color(0xFFC2732E).withValues(alpha: 0.72),
          const Color(0xFF9C541A).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(w - sideW * 1.4, 0, sideW * 1.4, h));

    // Vertical wooden shelf posts
    canvas.drawRect(Rect.fromLTWH(0, h * 0.08, sideW * 0.85, h * 0.80), leftWood);
    canvas.drawRect(
      Rect.fromLTWH(w - sideW * 0.85, h * 0.08, sideW * 0.85, h * 0.80),
      rightWood,
    );

    // Horizontal shelf ledges on left & right
    final shelfFill = Paint()..color = const Color(0xFFD88B3F).withValues(alpha: 0.52);
    final shelfShadow = Paint()..color = const Color(0xFF5D2D0A).withValues(alpha: 0.25);
    for (final yf in [0.22, 0.43, 0.62, 0.78]) {
      final y = h * yf;
      // Left ledge
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(-6, y, sideW * 1.15, 16), const Radius.circular(6)),
        shelfFill,
      );
      canvas.drawRect(Rect.fromLTWH(0, y + 14, sideW, 4), shelfShadow);

      // Right ledge
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w - sideW * 1.09, y + 10, sideW * 1.15, 16),
          const Radius.circular(6),
        ),
        shelfFill,
      );
      canvas.drawRect(Rect.fromLTWH(w - sideW, y + 24, sideW, 4), shelfShadow);
    }

    // Soft hanging wrench silhouette on top-left wall
    canvas.save();
    canvas.translate(w * 0.05, h * 0.19);
    canvas.rotate(0.28);
    final wrenchPaint = Paint()..color = const Color(0xFFDDE7F5).withValues(alpha: 0.34);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-7, -8, 14, 58), const Radius.circular(7)),
      wrenchPaint,
    );
    canvas.drawCircle(const Offset(0, -14), 17, wrenchPaint);
    canvas.drawCircle(
      const Offset(0, -21),
      8,
      Paint()..color = const Color(0xFF2875D4).withValues(alpha: 0.55),
    );
    canvas.restore();
  }

  void _draw3DHexNut(Canvas canvas, Offset center, double r, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    Path hexPath(Offset c, double rad) {
      final p = Path();
      for (int i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        final x = c.dx + math.cos(a) * rad;
        final y = c.dy + math.sin(a) * rad * 0.78;
        if (i == 0) {
          p.moveTo(x, y);
        } else {
          p.lineTo(x, y);
        }
      }
      return p..close();
    }

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, r * 0.55), width: r * 2.1, height: r * 0.9),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );
    // 3D side wall extrusion
    canvas.drawPath(hexPath(Offset(0, r * 0.32), r), Paint()..color = const Color(0xFF475569));
    // Metallic top face
    canvas.drawPath(
      hexPath(Offset.zero, r),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF1F5F9), Color(0xFFCBD5E1), Color(0xFF94A3B8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );
    canvas.drawPath(
      hexPath(Offset.zero, r),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFF334155),
    );
    // Recessed inner thread hole
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 0.88, height: r * 0.64),
      Paint()..color = const Color(0xFF334155),
    );
    canvas.restore();
  }

  void _draw3DWorkbenchBolt(Canvas canvas, Offset center, double scale) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.62);

    // Shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(0, scale * 0.55), width: scale * 2.4, height: scale * 0.8),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );

    // Threaded shaft
    final shaftRect = Rect.fromCenter(
      center: Offset(-scale * 0.55, 0),
      width: scale * 1.4,
      height: scale * 0.56,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(shaftRect, Radius.circular(scale * 0.16)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFE2E8F0), Color(0xFF94A3B8), Color(0xFF475569)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(shaftRect),
    );
    // Thread grooves
    final groove = Paint()
      ..color = const Color(0xFF334155).withValues(alpha: 0.55)
      ..strokeWidth = 1.8;
    for (int i = 0; i < 5; i++) {
      final x = -scale * 1.05 + i * (scale * 0.24);
      canvas.drawLine(Offset(x, -scale * 0.24), Offset(x + 3, scale * 0.24), groove);
    }

    // Chunky bolt head
    canvas.drawCircle(
      Offset(scale * 0.35, 0),
      scale * 0.54,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF8FAFC), Color(0xFFCBD5E1), Color(0xFF64748B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCircle(center: Offset(scale * 0.35, 0), radius: scale * 0.55)),
    );
    canvas.drawCircle(
      Offset(scale * 0.35, 0),
      scale * 0.54,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFF334155),
    );
    canvas.restore();
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _WorkshopBackdropPainter old) => false;
}

/// Top Branded OnScrewNuts Crest + Carved Wooden Plank Signboard (`Levels` or active tier name),
/// complete with rising 3D metallic screw, golden stars, and bolted corner screws.
class OnScrewNutsLevelsCrest extends StatelessWidget {
  final String boardLabel;

  const OnScrewNutsLevelsCrest({
    super.key,
    required this.boardLabel,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 102,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          // Top metallic 3D rising screw behind crest
          Positioned(
            top: -12,
            child: CustomPaint(
              size: const Size(180, 48),
              painter: _CrestTopScrewPainter(),
            ),
          ),

          // Lower attached bolted wooden plank signboard
          Positioned(
            top: 52,
            child: Container(
              width: 196,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFCC96E), Color(0xFFE9963A), Color(0xFFC46B1B)],
                  stops: [0.0, 0.52, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: const Color(0xFF6B3409), width: 2.6),
                boxShadow: [
                  const BoxShadow(
                    color: Color(0xFF5A2906),
                    offset: Offset(0, 4.2),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.30),
                    offset: const Offset(0, 7),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Top wooden bevel shine
                  Positioned(
                    top: 2.5,
                    left: 12,
                    right: 12,
                    height: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEAB5).withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  // Left bolted silver screw
                  const Positioned(left: 10, child: _MiniPlankScrew()),
                  // Right bolted silver screw
                  const Positioned(right: 10, child: _MiniPlankScrew()),
                  // Single crisp Text widget (ensures findsOneWidget for 'Levels'!)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Text(
                      boardLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF471C04),
                        letterSpacing: 0.3,
                        shadows: [
                          Shadow(
                            color: Color(0x99FFE6A8),
                            offset: Offset(0, 1.3),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Main Royal-Blue & Gold 3D OnScrewNuts Crest Banner
          Positioned(
            top: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2186FF), Color(0xFF0A4EC4), Color(0xFF07318A)],
                  stops: [0.0, 0.55, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFD84D), width: 2.8),
                boxShadow: [
                  const BoxShadow(
                    color: Color(0xFFB56A00),
                    offset: Offset(0, 3.6),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.34),
                    offset: const Offset(0, 6),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Text.rich(
                TextSpan(
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                    height: 1.05,
                    shadows: [
                      Shadow(color: Color(0xFF061E54), offset: Offset(-1.5, -1.5)),
                      Shadow(color: Color(0xFF061E54), offset: Offset(1.5, -1.5)),
                      Shadow(color: Color(0xFF061E54), offset: Offset(-1.5, 1.5)),
                      Shadow(color: Color(0xFF061E54), offset: Offset(1.5, 1.5)),
                      Shadow(color: Color(0xFF04143A), offset: Offset(0, 3.0)),
                    ],
                  ),
                  children: [
                    TextSpan(text: 'On', style: TextStyle(color: Colors.white)),
                    TextSpan(text: 'Screw', style: TextStyle(color: Color(0xFFFFD83B))),
                    TextSpan(text: 'Nuts', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPlankScrew extends StatelessWidget {
  const _MiniPlankScrew();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: [Color(0xFFFFFFFF), Color(0xFFCBD5E1), Color(0xFF64748B)],
        ),
        border: Border.all(color: const Color(0xFF334155), width: 1.3),
        boxShadow: const [
          BoxShadow(color: Color(0x55000000), offset: Offset(0, 1.2), blurRadius: 1),
        ],
      ),
      child: const Center(
        child: Icon(Icons.add_rounded, size: 10, color: Color(0xFF334155)),
      ),
    );
  }
}

class _CrestTopScrewPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;

    // Golden aura burst behind top screw
    canvas.drawCircle(
      Offset(cx, 24),
      26,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFF59D).withValues(alpha: 0.72),
            const Color(0xFFFFB300).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, 24), radius: 26)),
    );

    // Rising vertical tilted 3D silver screw
    canvas.save();
    canvas.translate(cx + 2, 16);
    canvas.rotate(0.14);

    // Shaft
    final shaft = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-6.5, 2, 13, 24),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      shaft,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF1F5F9), Color(0xFF94A3B8), Color(0xFF475569)],
        ).createShader(shaft.outerRect),
    );
    final groove = Paint()
      ..color = const Color(0xFF334155).withValues(alpha: 0.65)
      ..strokeWidth = 1.4;
    for (int i = 0; i < 4; i++) {
      final y = 7.0 + i * 4.5;
      canvas.drawLine(Offset(-6, y), Offset(6, y + 1.5), groove);
    }

    // Oval 3D screw head
    final headRect = const Rect.fromLTWH(-14, -9, 28, 16);
    canvas.drawOval(
      headRect.shift(const Offset(0, 2.5)),
      Paint()..color = const Color(0xFF475569),
    );
    canvas.drawOval(
      headRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFCBD5E1), Color(0xFF94A3B8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(headRect),
    );
    canvas.drawOval(
      headRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFF1E293B),
    );
    // Cross Phillips slot
    final slot = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-5.5, -1), const Offset(5.5, -1), slot);
    canvas.drawLine(const Offset(0, -4.5), const Offset(0, 2.5), slot);
    canvas.restore();

    // Small golden flanking stars on left & right of crest
    _drawMiniStar(canvas, Offset(cx - 64, 24), 8.5);
    _drawMiniStar(canvas, Offset(cx + 64, 22), 9.0);
  }

  void _drawMiniStar(Canvas canvas, Offset c, double r) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final a = -math.pi / 2 + i * (math.pi / 5);
      final rad = i.isEven ? r : r * 0.48;
      final pt = Offset(c.dx + math.cos(a) * rad, c.dy + math.sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFD83B));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = const Color(0xFF8C4600),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
