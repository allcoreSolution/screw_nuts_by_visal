import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/game_models.dart';

/// 3D Faceted Hexagon Gem icon used on the Vertical Levels screen cards
/// (Emerald Green, Sky Blue, Royal Purple, Silver Platinum, Golden Amber, Ruby Red).
class TierGemIcon extends StatelessWidget {
  final LevelTier tier;
  final double size;

  const TierGemIcon({
    super.key,
    required this.tier,
    this.size = 54,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TierGemPainter(
          topColor: tier.topColor,
          bottomColor: tier.bottomColor,
          highlightColor: tier.accentColor,
        ),
      ),
    );
  }
}

class _TierGemPainter extends CustomPainter {
  final Color topColor;
  final Color bottomColor;
  final Color highlightColor;

  const _TierGemPainter({
    required this.topColor,
    required this.bottomColor,
    required this.highlightColor,
  });

  List<Offset> _hexVertices(Offset center, double rx, double ry) {
    // Pointy-top hexagon: 0=top, 1=topRight, 2=botRight, 3=bottom, 4=botLeft, 5=topLeft
    return List<Offset>.generate(6, (i) {
      final angle = -math.pi / 2 + i * (math.pi / 3);
      return Offset(center.dx + math.cos(angle) * rx, center.dy + math.sin(angle) * ry);
    });
  }

  Path _poly(List<Offset> pts) {
    final p = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      p.lineTo(pts[i].dx, pts[i].dy);
    }
    p.close();
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.48;
    final rx = size.width * 0.42;
    final ry = size.height * 0.44;
    final depth = size.height * 0.08;

    // 1. Subtle metallic-grey ground shadow bevel directly under the gem
    final shadowVerts = _hexVertices(Offset(cx, cy + depth), rx * 0.99, ry * 0.98);
    canvas.drawPath(
      _poly(shadowVerts),
      Paint()..color = const Color(0xFF7B8596).withValues(alpha: 0.42),
    );

    // 2. Main outer hexagon face
    final outer = _hexVertices(Offset(cx, cy), rx, ry);
    final inner = _hexVertices(Offset(cx, cy - ry * 0.04), rx * 0.58, ry * 0.56);

    // Rich vertical gradient base
    canvas.drawPath(
      _poly(outer),
      Paint()
        ..shader = LinearGradient(
          colors: [highlightColor, topColor, bottomColor],
          stops: const [0.0, 0.52, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );

    // 3. Six directional crystal facets for authentic 3D gem depth
    final facetColors = [
      Color.lerp(highlightColor, Colors.white, 0.25)!, // 0->1 top-right bright
      Color.lerp(topColor, highlightColor, 0.18)!, // 1->2 right mid
      Color.lerp(bottomColor, Colors.black, 0.12)!, // 2->3 bottom-right dark
      bottomColor, // 3->4 bottom-left deep
      Color.lerp(topColor, bottomColor, 0.18)!, // 4->5 left mid
      Color.lerp(highlightColor, Colors.white, 0.35)!, // 5->0 top-left brightest
    ];

    for (int i = 0; i < 6; i++) {
      final next = (i + 1) % 6;
      final facet = _poly([outer[i], outer[next], inner[next], inner[i]]);
      canvas.drawPath(facet, Paint()..color = facetColors[i]);
    }

    // 4. Center elevated crown hexagon table with soft diagonal sheen
    canvas.drawPath(
      _poly(inner),
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(highlightColor, Colors.white, 0.32)!,
            topColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromCenter(center: Offset(cx, cy), width: rx * 1.2, height: ry * 1.2)),
    );

    // 5. Crisp bottom-edge darker bevel strip for chunky 3D silhouette
    final rimPath = Path()
      ..moveTo(outer[2].dx, outer[2].dy)
      ..lineTo(outer[3].dx, outer[3].dy)
      ..lineTo(outer[4].dx, outer[4].dy)
      ..lineTo(outer[4].dx, outer[4].dy + depth * 0.55)
      ..lineTo(outer[3].dx, outer[3].dy + depth * 0.65)
      ..lineTo(outer[2].dx, outer[2].dy + depth * 0.55)
      ..close();
    canvas.drawPath(
      rimPath,
      Paint()..color = Color.lerp(bottomColor, Colors.black, 0.24)!,
    );

    // 6. Subtle bright top highlight line along upper crown edges
    final highlightLine = Path()
      ..moveTo(inner[5].dx, inner[5].dy)
      ..lineTo(inner[0].dx, inner[0].dy)
      ..lineTo(inner[1].dx, inner[1].dy);
    canvas.drawPath(
      highlightLine,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.65),
    );
  }

  @override
  bool shouldRepaint(covariant _TierGemPainter old) =>
      old.topColor != topColor ||
      old.bottomColor != bottomColor ||
      old.highlightColor != highlightColor;
}

/// Rich metallic 3D workshop pill color palette for each of the 6 vertical tiers,
/// matching the vibrant green/blue/purple/amber/gold/crimson hierarchy.
class TierWorkshopPalette {
  final Color pillLight;
  final Color pillMid;
  final Color pillDark;
  final Color rimColor;
  final Color deepShadow;
  final Color hexInnerTop;
  final Color hexInnerBottom;
  final Color boltLight;
  final Color boltMid;
  final Color boltDark;
  final Color playTop;
  final Color playBottom;

  const TierWorkshopPalette({
    required this.pillLight,
    required this.pillMid,
    required this.pillDark,
    required this.rimColor,
    required this.deepShadow,
    required this.hexInnerTop,
    required this.hexInnerBottom,
    required this.boltLight,
    required this.boltMid,
    required this.boltDark,
    required this.playTop,
    required this.playBottom,
  });

  static TierWorkshopPalette of(LevelTier tier) {
    switch (tier) {
      case LevelTier.easy: // Beginner (Lime Green)
        return const TierWorkshopPalette(
          pillLight: Color(0xFFB4F84D),
          pillMid: Color(0xFF52C21A),
          pillDark: Color(0xFF1E7E0B),
          rimColor: Color(0xFF145207),
          deepShadow: Color(0xFF0E3D05),
          hexInnerTop: Color(0xFF2B8A0E),
          hexInnerBottom: Color(0xFF134D06),
          boltLight: Color(0xFFF8FAFC),
          boltMid: Color(0xFFCBD5E1),
          boltDark: Color(0xFF52637A),
          playTop: Color(0xFF66E62E),
          playBottom: Color(0xFF1B8A0A),
        );
      case LevelTier.medium: // Intermediate (Sky / Cobalt Blue)
        return const TierWorkshopPalette(
          pillLight: Color(0xFF7FD9FF),
          pillMid: Color(0xFF2289F2),
          pillDark: Color(0xFF0C4EB8),
          rimColor: Color(0xFF07317A),
          deepShadow: Color(0xFF052157),
          hexInnerTop: Color(0xFF0F56BD),
          hexInnerBottom: Color(0xFF082D6E),
          boltLight: Color(0xFFE0F4FF),
          boltMid: Color(0xFF7EC5FA),
          boltDark: Color(0xFF1C5AA8),
          playTop: Color(0xFF47B8FF),
          playBottom: Color(0xFF0E5AD6),
        );
      case LevelTier.hard: // Advanced (Royal Purple)
        return const TierWorkshopPalette(
          pillLight: Color(0xFFE39BFF),
          pillMid: Color(0xFF9C3CF0),
          pillDark: Color(0xFF5A10A8),
          rimColor: Color(0xFF39086E),
          deepShadow: Color(0xFF26054D),
          hexInnerTop: Color(0xFF6918B5),
          hexInnerBottom: Color(0xFF3B0970),
          boltLight: Color(0xFFF6D9FF),
          boltMid: Color(0xFFC678FF),
          boltDark: Color(0xFF5F18A8),
          playTop: Color(0xFFC75CFF),
          playBottom: Color(0xFF6D14C4),
        );
      case LevelTier.expert: // Expert (Warm Amber Orange-Gold)
        return const TierWorkshopPalette(
          pillLight: Color(0xFFFFDE6B),
          pillMid: Color(0xFFFA9C1B),
          pillDark: Color(0xFFC95B00),
          rimColor: Color(0xFF7A3100),
          deepShadow: Color(0xFF572100),
          hexInnerTop: Color(0xFF994404),
          hexInnerBottom: Color(0xFF5E2402),
          boltLight: Color(0xFFFFF3A3),
          boltMid: Color(0xFFFFBF2B),
          boltDark: Color(0xFFAD5200),
          playTop: Color(0xFFFFC13B),
          playBottom: Color(0xFFD96400),
        );
      case LevelTier.master: // Master (Radiant Sun-Gold)
        return const TierWorkshopPalette(
          pillLight: Color(0xFFFFF385),
          pillMid: Color(0xFFFFB91C),
          pillDark: Color(0xFFDB6A00),
          rimColor: Color(0xFF803800),
          deepShadow: Color(0xFF592400),
          hexInnerTop: Color(0xFF9E5606),
          hexInnerBottom: Color(0xFF592B02),
          boltLight: Color(0xFFF1F5F9),
          boltMid: Color(0xFF9FB4CC),
          boltDark: Color(0xFF3D526B),
          playTop: Color(0xFFFFD845),
          playBottom: Color(0xFFDE7000),
        );
      case LevelTier.legend: // Legend (Fiery Crimson-Red & Gold)
        return const TierWorkshopPalette(
          pillLight: Color(0xFFFF8375),
          pillMid: Color(0xFFEB262E),
          pillDark: Color(0xFFA10A16),
          rimColor: Color(0xFF5E050C),
          deepShadow: Color(0xFF420308),
          hexInnerTop: Color(0xFF8C0D18),
          hexInnerBottom: Color(0xFF4A060C),
          boltLight: Color(0xFFE5D4FF),
          boltMid: Color(0xFF9E6BFF),
          boltDark: Color(0xFF4A18A8),
          playTop: Color(0xFFFF5252),
          playBottom: Color(0xFFB50B18),
        );
    }
  }
}

/// Escalating 3D Workshop Tier Medallion with hexagon emblem, 3D tilted screw/bolt,
/// and prestige ornaments (Beginner rays, Expert crown, Master crown + laurel wreath,
/// Legend jeweled crown + golden wings + gem sparkles).
class TierBoltMedallion extends StatelessWidget {
  final LevelTier tier;
  final double size;

  const TierBoltMedallion({
    super.key,
    required this.tier,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TierBoltMedallionPainter(
          tier: tier,
          palette: TierWorkshopPalette.of(tier),
        ),
      ),
    );
  }
}

class _TierBoltMedallionPainter extends CustomPainter {
  final LevelTier tier;
  final TierWorkshopPalette palette;

  const _TierBoltMedallionPainter({
    required this.tier,
    required this.palette,
  });

  Path _hexPath(Offset center, double r) {
    final p = Path();
    for (int i = 0; i < 6; i++) {
      final a = -math.pi / 2 + i * (math.pi / 3);
      final x = center.dx + math.cos(a) * r;
      final y = center.dy + math.sin(a) * r;
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    return p..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.54;
    final r = size.width * 0.39;

    // 1. Legend Golden Angel Wings spreading behind the hexagon
    if (tier == LevelTier.legend) {
      _drawGoldenWings(canvas, Offset(cx, cy + 2), r);
    }

    // 2. Outer metallic hexagon medallion frame with 3D bottom extrusion
    final outerShadow = _hexPath(Offset(cx, cy + 3.0), r * 1.04);
    canvas.drawPath(outerShadow, Paint()..color = palette.rimColor);

    final outerHex = _hexPath(Offset(cx, cy), r * 1.04);
    canvas.drawPath(
      outerHex,
      Paint()
        ..shader = LinearGradient(
          colors: tier == LevelTier.master || tier == LevelTier.legend
              ? const [Color(0xFFFFF59D), Color(0xFFFFBE26), Color(0xFFC46200)]
              : [palette.pillLight, palette.pillMid, palette.pillDark],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r * 1.1)),
    );
    canvas.drawPath(
      outerHex,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = palette.rimColor,
    );

    // 3. Recessed darker inner hexagon cavity
    final innerHex = _hexPath(Offset(cx, cy), r * 0.80);
    canvas.drawPath(
      innerHex,
      Paint()
        ..shader = LinearGradient(
          colors: [palette.hexInnerTop, palette.hexInnerBottom],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.85)),
    );
    canvas.drawPath(
      innerHex,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.25),
    );

    // 4. Master Golden Laurel Wreath embracing left & right sides
    if (tier == LevelTier.master) {
      _drawLaurelWreath(canvas, Offset(cx, cy + 2), r * 0.98);
    }

    // 5. Center Chunky 3D Tilted Phillips Bolt / Screw
    _draw3DMedallionBolt(canvas, Offset(cx, cy + 1), r * 0.82);

    // 6. Tier-specific top prestige ornaments
    if (tier == LevelTier.easy) {
      // Beginner: playful green burst lines top-left + mini golden star top-right
      _drawMiniStar(canvas, Offset(cx + r * 0.82, cy - r * 0.45), r * 0.30);
    } else if (tier == LevelTier.expert ||
        tier == LevelTier.master ||
        tier == LevelTier.legend) {
      // Expert / Master / Legend: Royal Golden Crown perched atop bolt!
      _drawRoyalCrown(
        canvas,
        Offset(cx - (tier == LevelTier.expert ? 2 : 0), cy - r * 0.84),
        r * (tier == LevelTier.legend ? 0.64 : 0.56),
        jeweled: tier == LevelTier.legend,
      );
      if (tier == LevelTier.legend) {
        _drawMiniStar(canvas, Offset(cx - r * 0.86, cy - r * 0.62), r * 0.24);
        _drawMiniStar(canvas, Offset(cx + r * 0.86, cy - r * 0.62), r * 0.24);
      }
    }
  }

  void _draw3DMedallionBolt(Canvas canvas, Offset center, double scale) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.14);

    // Drop shadow behind bolt
    canvas.drawOval(
      Rect.fromCenter(center: Offset(1.5, scale * 0.38), width: scale * 0.9, height: scale * 1.15),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );

    // Threaded cylindrical shaft
    final shaftRect = Rect.fromCenter(
      center: Offset(0, scale * 0.34),
      width: scale * 0.58,
      height: scale * 0.88,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(shaftRect, Radius.circular(scale * 0.22)),
      Paint()
        ..shader = LinearGradient(
          colors: [palette.boltLight, palette.boltMid, palette.boltDark],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(shaftRect),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(shaftRect, Radius.circular(scale * 0.22)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0xFF1E293B),
    );

    // Diagonal metallic screw threads
    final threadPaint = Paint()
      ..color = const Color(0xFF1E293B).withValues(alpha: 0.58)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final threadShine = Paint()
      ..color = Colors.white.withValues(alpha: 0.48)
      ..strokeWidth = 1.0;
    for (int i = 0; i < 4; i++) {
      final y = scale * (0.04 + i * 0.19);
      canvas.drawLine(Offset(-scale * 0.27, y), Offset(scale * 0.27, y + 2.2), threadPaint);
      canvas.drawLine(Offset(-scale * 0.22, y - 1.3), Offset(scale * 0.20, y + 0.7), threadShine);
    }

    // Thick 3D bolt head side skirt
    final headTopRect = Rect.fromCenter(
      center: Offset(0, -scale * 0.26),
      width: scale * 1.12,
      height: scale * 0.66,
    );
    final headSideRect = headTopRect.shift(Offset(0, scale * 0.19));
    canvas.drawOval(headSideRect, Paint()..color = palette.boltDark);
    canvas.drawOval(
      headSideRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFF1E293B),
    );

    // Glossy 3D top face of bolt head
    canvas.drawOval(
      headTopRect,
      Paint()
        ..shader = LinearGradient(
          colors: [Colors.white, palette.boltLight, palette.boltMid],
          stops: const [0.0, 0.45, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(headTopRect),
    );
    canvas.drawOval(
      headTopRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFF1E293B),
    );

    // Crisp recessed Phillips '+' cross slot on top head
    final crossPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = (scale * 0.14).clamp(2.2, 3.6)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(-scale * 0.24, -scale * 0.26),
      Offset(scale * 0.24, -scale * 0.26),
      crossPaint,
    );
    canvas.drawLine(
      Offset(0, -scale * 0.41),
      Offset(0, -scale * 0.11),
      crossPaint,
    );

    canvas.restore();
  }

  void _drawRoyalCrown(Canvas canvas, Offset center, double width, {required bool jeweled}) {
    final h = width * 0.62;
    final path = Path()
      ..moveTo(center.dx - width * 0.48, center.dy + h * 0.42)
      ..lineTo(center.dx - width * 0.56, center.dy - h * 0.30)
      ..lineTo(center.dx - width * 0.22, center.dy + h * 0.04)
      ..lineTo(center.dx, center.dy - h * 0.48)
      ..lineTo(center.dx + width * 0.22, center.dy + h * 0.04)
      ..lineTo(center.dx + width * 0.56, center.dy - h * 0.30)
      ..lineTo(center.dx + width * 0.48, center.dy + h * 0.42)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFF59D), Color(0xFFFFCA28), Color(0xFFE67E00)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromCenter(center: center, width: width, height: h)),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF6B3100),
    );

    // Crown tip pearls
    final pearl = Paint()..color = const Color(0xFFFFF9C4);
    for (final pt in [
      Offset(center.dx - width * 0.55, center.dy - h * 0.34),
      Offset(center.dx, center.dy - h * 0.52),
      Offset(center.dx + width * 0.55, center.dy - h * 0.34),
    ]) {
      canvas.drawCircle(pt, 2.3, pearl);
    }

    if (jeweled) {
      // Ruby & emerald jewels on Legend crown band
      canvas.drawCircle(
        Offset(center.dx, center.dy + h * 0.16),
        2.6,
        Paint()..color = const Color(0xFFEF4444),
      );
      canvas.drawCircle(
        Offset(center.dx - width * 0.25, center.dy + h * 0.18),
        2.0,
        Paint()..color = const Color(0xFF22C55E),
      );
      canvas.drawCircle(
        Offset(center.dx + width * 0.25, center.dy + h * 0.18),
        2.0,
        Paint()..color = const Color(0xFF38BDF8),
      );
    }
  }

  void _drawLaurelWreath(Canvas canvas, Offset center, double radius) {
    final leafPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFF59D), Color(0xFFFFB300)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    final leafStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = const Color(0xFF7A3800);

    for (final side in [-1.0, 1.0]) {
      for (int i = 0; i < 4; i++) {
        final angle = (side > 0 ? 0.12 : math.pi - 0.12) + side * (i - 1.5) * 0.36;
        final pos = Offset(
          center.dx + math.cos(angle) * radius * 0.96,
          center.dy + math.sin(angle) * radius * 0.88,
        );
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(angle + side * 0.7);
        final leaf = Rect.fromCenter(center: Offset.zero, width: 9.5, height: 4.8);
        canvas.drawOval(leaf, leafPaint);
        canvas.drawOval(leaf, leafStroke);
        canvas.restore();
      }
    }
  }

  void _drawGoldenWings(Canvas canvas, Offset center, double r) {
    final wingGrad = const LinearGradient(
      colors: [Color(0xFFFFF59D), Color(0xFFFFC107), Color(0xFFE65100)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0xFF6B2400);

    for (final side in [-1.0, 1.0]) {
      for (int f = 0; f < 3; f++) {
        final feather = Path();
        final yBase = center.dy - r * 0.18 + f * (r * 0.28);
        final reach = r * (1.42 - f * 0.14);
        feather.moveTo(center.dx + side * r * 0.65, yBase);
        feather.quadraticBezierTo(
          center.dx + side * reach * 0.92,
          yBase - r * 0.42,
          center.dx + side * reach,
          yBase - r * 0.14,
        );
        feather.quadraticBezierTo(
          center.dx + side * reach * 0.82,
          yBase + r * 0.24,
          center.dx + side * r * 0.62,
          yBase + r * 0.22,
        );
        feather.close();
        canvas.drawPath(
          feather,
          Paint()..shader = wingGrad.createShader(Rect.fromCircle(center: center, radius: r * 1.4)),
        );
        canvas.drawPath(feather, stroke);
      }
    }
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
    canvas.drawPath(path, Paint()..color = const Color(0xFFFFDE3B));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = const Color(0xFF7A3A00),
    );
  }

  @override
  bool shouldRepaint(covariant _TierBoltMedallionPainter old) => old.tier != tier;
}
