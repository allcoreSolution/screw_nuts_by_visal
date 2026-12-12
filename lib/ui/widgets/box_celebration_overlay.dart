import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'cartoon_icons.dart';

/// Shared helper to build a crisp, plump 5-point cartoon star path (matching reference UI).
Path buildCartoonStarPath(Offset center, double outerRadius, {double innerRatio = 0.50}) {
  final path = Path();
  final innerRadius = outerRadius * innerRatio;
  const points = 5;
  final step = math.pi / points;
  double angle = -math.pi / 2;

  for (int i = 0; i < points * 2; i++) {
    final r = i.isEven ? outerRadius : innerRadius;
    final x = center.dx + math.cos(angle) * r;
    final y = center.dy + math.sin(angle) * r;
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
    angle += step;
  }
  path.close();
  return path;
}

/// Draws a single chunky 3D faceted golden cartoon star with bottom extrusion thickness,
/// 5-arm pyramidal facet shading, glossy top specular shine, and dark brown-gold rim.
void paintGlossyGoldenStar(
  Canvas canvas,
  Offset center,
  double radius, {
  double rotation = 0.0,
  double opacity = 1.0,
}) {
  if (radius <= 0.5 || opacity <= 0.01) return;
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(rotation);

  final starPath = buildCartoonStarPath(Offset.zero, radius, innerRatio: 0.52);

  // 1. Soft drop shadow underneath
  canvas.save();
  canvas.translate(0, radius * 0.24);
  canvas.drawPath(
    starPath,
    Paint()..color = const Color(0xFF4A2500).withValues(alpha: 0.30 * opacity),
  );
  canvas.restore();

  // 2. Chunky 3D Extruded Bottom Rim (solid metallic gold thickness)
  canvas.save();
  canvas.translate(0, radius * 0.15);
  canvas.drawPath(
    starPath,
    Paint()..color = const Color(0xFFB85E00).withValues(alpha: opacity),
  );
  canvas.drawPath(
    starPath,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (radius * 0.14).clamp(1.4, 3.0)
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF6B3700).withValues(alpha: opacity),
  );
  canvas.restore();

  // 3. Main warm golden gradient body
  final fillPaint = Paint()
    ..shader = LinearGradient(
      colors: [
        const Color(0xFFFFF6A3).withValues(alpha: opacity),
        const Color(0xFFFFCA28).withValues(alpha: opacity),
        const Color(0xFFF07F08).withValues(alpha: opacity),
      ],
      stops: const [0.0, 0.48, 1.0],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius));
  canvas.drawPath(starPath, fillPaint);

  // 4. 5-Arm 3D Pyramidal Facet Shading (light vs shadow ridges radiating from center)
  final innerR = radius * 0.52;
  for (int i = 0; i < 5; i++) {
    final tipAngle = -math.pi / 2 + i * (2 * math.pi / 5);
    final leftAngle = tipAngle - math.pi / 5;
    final rightAngle = tipAngle + math.pi / 5;
    final tip = Offset(math.cos(tipAngle) * radius, math.sin(tipAngle) * radius);
    final leftValley = Offset(math.cos(leftAngle) * innerR, math.sin(leftAngle) * innerR);
    final rightValley = Offset(math.cos(rightAngle) * innerR, math.sin(rightAngle) * innerR);

    final lightFacet = Path()
      ..moveTo(0, 0)
      ..lineTo(leftValley.dx, leftValley.dy)
      ..lineTo(tip.dx, tip.dy)
      ..close();
    canvas.drawPath(
      lightFacet,
      Paint()..color = Colors.white.withValues(alpha: 0.24 * opacity),
    );

    final shadowFacet = Path()
      ..moveTo(0, 0)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(rightValley.dx, rightValley.dy)
      ..close();
    canvas.drawPath(
      shadowFacet,
      Paint()..color = const Color(0xFFC45B00).withValues(alpha: 0.18 * opacity),
    );
  }

  // 5. Crisp specular gloss dot near top-left ridge
  canvas.drawCircle(
    Offset(-radius * 0.14, -radius * 0.24),
    radius * 0.17,
    Paint()..color = Colors.white.withValues(alpha: 0.72 * opacity),
  );

  // 6. Cartoon dark brown-gold outline
  canvas.drawPath(
    starPath,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (radius * 0.13).clamp(1.4, 2.8)
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF7A4406).withValues(alpha: opacity),
  );

  canvas.restore();
}

/// Animated 3D colored toolbox lid that drops & snaps over a full 3-screw box,
/// pops 3 glossy golden stars in a triangle formation right on the lid,
/// and hands them off seamlessly to [FlyingStarsOverlay] at [starLiftOffT].
class ToolboxLidCover extends StatelessWidget {
  final ScrewColor color;

  /// Normalized toolbox completion progress (0.0 -> 1.0):
  /// - 0.00..0.30: lid drops/snaps down onto box with wrench & screwdriver emblem
  /// - 0.30..0.65: 3 golden stars pop onto the closed lid in triangle formation (1 top, 2 bottom)
  /// - 0.65..1.00: static lid stars hand off to flying stars while closed box glides & vanishes out
  final double progress;

  static const double lidSealT = 0.30;
  static const double starLiftOffT = 0.65;

  /// Relative triangle positions (0..1 of lid width/height) matching the 3 screw holes:
  /// Star 0 = top-center, Star 1 = bottom-left, Star 2 = bottom-right.
  static const List<Offset> triangleAnchors = [
    Offset(0.50, 0.29),
    Offset(0.29, 0.59),
    Offset(0.71, 0.59),
  ];

  static const List<double> _starAppearStarts = [0.31, 0.38, 0.45];

  const ToolboxLidCover({
    super.key,
    required this.color,
    required this.progress,
  });

  /// Compute lid descent factor (0 = open above, 1 = fully closed over box).
  static double lidCloseFraction(double progress) {
    final t = (progress / lidSealT).clamp(0.0, 1.0);
    return Curves.easeOutBack.transform(t).clamp(0.0, 1.08);
  }

  /// Compute impact flash intensity right as the lid seals at progress ~= 0.30.
  static double sealFlash(double progress) {
    if (progress < 0.24 || progress > 0.46) return 0.0;
    final t = ((progress - 0.24) / 0.22).clamp(0.0, 1.0);
    return math.sin(t * math.pi).clamp(0.0, 1.0);
  }

  /// Scale of star [starIndex] (0=top, 1=bottom-left, 2=bottom-right) sitting on the lid.
  /// Returns 0 before its staggered pop-in or once handed off to [FlyingStarsOverlay] at 0.65.
  static double lidStarScale(int starIndex, double progress) {
    if (progress < _starAppearStarts[starIndex] || progress >= starLiftOffT) {
      return 0.0;
    }
    final localT = ((progress - _starAppearStarts[starIndex]) / 0.16).clamp(0.0, 1.0);
    // Elastic pop-in followed by gentle celebratory shimmer pulse before lift-off
    final pop = Curves.elasticOut.transform(localT);
    final shimmer = localT >= 1.0
        ? 1.0 + math.sin((progress - _starAppearStarts[starIndex] - 0.16) * 28.0) * 0.05
        : 1.0;
    return (pop * shimmer).clamp(0.0, 1.25);
  }

  @override
  Widget build(BuildContext context) {
    final p = progress.clamp(0.0, 1.0);
    final closeT = lidCloseFraction(p);
    final flash = sealFlash(p);

    return CustomPaint(
      painter: _ToolboxLidPainter(
        color: color,
        closeT: closeT,
        flash: flash,
        progress: p,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ToolboxLidPainter extends CustomPainter {
  final ScrewColor color;
  final double closeT;
  final double flash;
  final double progress;

  const _ToolboxLidPainter({
    required this.color,
    required this.closeT,
    required this.flash,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || closeT <= 0.01) return;

    final lidOpacity = (closeT * 2.2).clamp(0.0, 1.0);
    final yOffset = (1.0 - closeT.clamp(0.0, 1.0)) * (-size.height * 0.68);
    // Subtle squash bounce right at seal moment
    final squashX = 1.0 + flash * 0.06;
    final squashY = 1.0 - flash * 0.05;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2 + yOffset);
    canvas.scale(squashX, squashY);
    canvas.translate(-size.width / 2, -size.height / 2);

    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect.deflate(1.0), const Radius.circular(18));

    // Bottom 3D lip shadow inside lid
    final lipRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1.5, 4.5, size.width - 3.0, size.height - 5.5),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      lipRect,
      Paint()..color = color.darkRim.withValues(alpha: 0.92 * lidOpacity),
    );

    // Main lid top face (slightly raised above bottom bevel for pillowy 3D look)
    final topRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1.5, 1.5, size.width - 3.0, size.height - 8.0),
      const Radius.circular(17),
    );
    final topColor = Color.lerp(color.fill, Colors.white, 0.14)!;
    final bottomColor = Color.lerp(color.fill, color.darkRim, 0.12)!;
    canvas.drawRRect(
      topRect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            topColor.withValues(alpha: lidOpacity),
            color.fill.withValues(alpha: lidOpacity),
            bottomColor.withValues(alpha: lidOpacity),
          ],
          stops: const [0.0, 0.55, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );

    // Soft glossy arc highlight along the top edge of the lid
    final glossRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.14, 4.5, size.width * 0.72, size.height * 0.18),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      glossRect,
      Paint()..color = Colors.white.withValues(alpha: 0.28 * lidOpacity),
    );

    // Outer cartoon rim
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = color.darkRim.withValues(alpha: lidOpacity),
    );

    // Center crossed Wrench & Screwdriver emblem (dims softly into watermark when 3 stars pop in!)
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    final emblemR = math.min(size.width, size.height) * 0.24;
    final starCoverFade = progress >= ToolboxLidCover.lidSealT && progress < ToolboxLidCover.starLiftOffT
        ? ((progress - ToolboxLidCover.lidSealT) / 0.14).clamp(0.0, 1.0)
        : 0.0;
    final emblemOpacity = (0.92 - starCoverFade * 0.64).clamp(0.26, 0.92);
    final emblemColor = Colors.white.withValues(alpha: emblemOpacity * lidOpacity);

    canvas.save();
    canvas.translate(cx, cy);

    // 1. Diagonal Wrench (bottom-left to top-right)
    canvas.save();
    canvas.rotate(-math.pi / 4);
    final wrenchPaint = Paint()
      ..color = emblemColor
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: emblemR * 1.75, height: emblemR * 0.34),
        Radius.circular(emblemR * 0.16),
      ),
      wrenchPaint,
    );
    // Open C-jaw at right end
    canvas.drawCircle(Offset(emblemR * 0.85, 0), emblemR * 0.36, wrenchPaint);
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(emblemR * 1.06, 0),
        width: emblemR * 0.36,
        height: emblemR * 0.28,
      ),
      Paint()..color = color.fill.withValues(alpha: lidOpacity),
    );
    // Rounded tail at left end
    canvas.drawCircle(Offset(-emblemR * 0.84, 0), emblemR * 0.24, wrenchPaint);
    canvas.restore();

    // 2. Diagonal Screwdriver (top-left to bottom-right)
    canvas.save();
    canvas.rotate(math.pi / 4);
    final driverPaint = Paint()
      ..color = emblemColor
      ..style = PaintingStyle.fill;
    // Handle (bottom-right)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(emblemR * 0.46, 0),
          width: emblemR * 0.86,
          height: emblemR * 0.44,
        ),
        Radius.circular(emblemR * 0.20),
      ),
      driverPaint,
    );
    // Thin shaft + flat tip (top-left)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(-emblemR * 0.35, 0),
          width: emblemR * 0.96,
          height: emblemR * 0.20,
        ),
        Radius.circular(emblemR * 0.08),
      ),
      driverPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(-emblemR * 0.84, 0),
          width: emblemR * 0.26,
          height: emblemR * 0.30,
        ),
        Radius.circular(emblemR * 0.06),
      ),
      driverPaint,
    );
    canvas.restore();

    canvas.restore();

    // 4 crisp twinkling diamond sparkles around emblem
    final sparkAlpha = (0.55 + flash * 0.45) * lidOpacity;
    final sparkPositions = [
      Offset(cx - emblemR * 1.38, cy + emblemR * 0.22),
      Offset(cx + emblemR * 1.36, cy + emblemR * 0.20),
      Offset(cx - emblemR * 0.92, cy - emblemR * 0.92),
      Offset(cx + emblemR * 1.02, cy - emblemR * 0.78),
    ];
    for (int i = 0; i < sparkPositions.length; i++) {
      final pulse = 0.65 + 0.35 * math.sin((progress * 14.0) + i * 1.6);
      final sr = (i < 2 ? 4.8 : 3.2) * pulse;
      _drawFourPointSparkle(
        canvas,
        sparkPositions[i],
        sr,
        const Color(0xFFFFF4B8).withValues(alpha: sparkAlpha),
      );
    }

    // Seal flash overlay
    if (flash > 0.01) {
      canvas.drawRRect(
        topRect,
        Paint()..color = Colors.white.withValues(alpha: flash * 0.42),
      );
    }

    // Beat 2 (0.31..0.65): 3 glossy 3D golden stars pop right onto the closed lid in triangle formation!
    final starBaseR = math.min(size.width, size.height) * 0.195;
    const starTilts = [0.0, -0.10, 0.10];
    for (int i = 0; i < 3; i++) {
      final sScale = ToolboxLidCover.lidStarScale(i, progress);
      if (sScale <= 0.01) continue;
      final anchor = ToolboxLidCover.triangleAnchors[i];
      final starCenter = Offset(size.width * anchor.dx, size.height * anchor.dy);

      // Subtle pop burst sparkles right as each star appears
      final popAge = (progress - ToolboxLidCover._starAppearStarts[i]) / 0.16;
      if (popAge > 0.0 && popAge < 1.0) {
        final ringR = starBaseR * (0.9 + popAge * 0.85);
        final ringAlpha = (1.0 - popAge).clamp(0.0, 1.0) * 0.8;
        for (int k = 0; k < 4; k++) {
          final a = k * (math.pi / 2) + math.pi / 4;
          final spPos = starCenter + Offset(math.cos(a) * ringR, math.sin(a) * ringR);
          _drawFourPointSparkle(
            canvas,
            spPos,
            3.5 * (1.0 - popAge * 0.5),
            const Color(0xFFFFF3A1).withValues(alpha: ringAlpha),
          );
        }
      }

      paintGlossyGoldenStar(
        canvas,
        starCenter,
        starBaseR * sScale,
        rotation: starTilts[i],
      );
    }

    // Beat 4 (0.65..1.00): Soft cartoon puff & golden sparkle dissolve as filled box vanishes
    if (progress >= ToolboxLidCover.starLiftOffT) {
      final exitT =
          ((progress - ToolboxLidCover.starLiftOffT) / (1.0 - ToolboxLidCover.starLiftOffT))
              .clamp(0.0, 1.0);
      final dissolveFlash = math.sin(exitT * math.pi).clamp(0.0, 1.0);
      if (dissolveFlash > 0.01) {
        canvas.drawRRect(
          topRect,
          Paint()..color = Colors.white.withValues(alpha: dissolveFlash * 0.26),
        );
      }
      final puffAlpha = (1.0 - exitT).clamp(0.0, 1.0);
      if (puffAlpha > 0.02) {
        final baseRadius = math.min(size.width, size.height) * 0.36;
        for (int k = 0; k < 6; k++) {
          final angle = k * (math.pi / 3.0) + exitT * 0.45;
          final dist = baseRadius * (0.55 + exitT * 0.95);
          final pos = Offset(cx + math.cos(angle) * dist, cy + math.sin(angle) * dist);
          // Soft cartoon cloud puff dot
          canvas.drawCircle(
            pos,
            (4.8 - exitT * 2.4).clamp(1.2, 5.0),
            Paint()..color = Colors.white.withValues(alpha: puffAlpha * 0.60),
          );
          // Accompanying golden sparkle
          _drawFourPointSparkle(
            canvas,
            Offset(
              cx + math.cos(angle + 0.3) * (dist * 1.12),
              cy + math.sin(angle + 0.3) * (dist * 1.12),
            ),
            (4.6 * puffAlpha).clamp(1.0, 4.6),
            const Color(0xFFFFE57F).withValues(alpha: puffAlpha * 0.9),
          );
        }
      }
    }

    canvas.restore();
  }

  void _drawFourPointSparkle(Canvas canvas, Offset c, double r, Color color) {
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
  bool shouldRepaint(covariant _ToolboxLidPainter old) =>
      old.color != color ||
      old.closeT != closeT ||
      old.flash != flash ||
      old.progress != progress;
}

/// Top-right Star Progress Badge with bottom-to-top golden fill (0% -> 100%),
/// impact bounce when flying stars land, and golden glow burst at 100%.
class StarProgressBadge extends StatelessWidget {
  final int displayPercent;

  /// Smooth fill fraction 0.0 -> 1.0 (bottom-to-top golden fill inside star).
  final double fillFraction;

  /// 0.0 -> 1.0 pulse intensity triggered when a flying star lands in the badge.
  final double landingPulse;

  /// True once the level reaches 100% completion.
  final bool isFull;

  const StarProgressBadge({
    super.key,
    required this.displayPercent,
    required this.fillFraction,
    this.landingPulse = 0.0,
    this.isFull = false,
  });

  @override
  Widget build(BuildContext context) {
    final clampedPulse = landingPulse.clamp(0.0, 1.0);
    final bounceScale = 1.0 + math.sin(clampedPulse * math.pi) * 0.24;

    return Transform.scale(
      scale: bounceScale,
      child: SizedBox(
        width: 52,
        height: 52,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            CustomPaint(
              size: const Size(52, 52),
              painter: _StarProgressBadgePainter(
                fillFraction: fillFraction.clamp(0.0, 1.0),
                pulse: clampedPulse,
                isFull: isFull,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: OutlinedGameText(
                '$displayPercent%',
                fontSize: displayPercent >= 100 ? 11.0 : 12.0,
                strokeWidth: 2.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StarProgressBadgePainter extends CustomPainter {
  final double fillFraction;
  final double pulse;
  final bool isFull;

  const _StarProgressBadgePainter({
    required this.fillFraction,
    required this.pulse,
    required this.isFull,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.48;
    final starPath = buildCartoonStarPath(center, outerR, innerRatio: 0.56);

    // Outer golden aura when star lands or at 100%
    if (pulse > 0.02 || isFull) {
      final auraAlpha = isFull ? (0.45 + pulse * 0.35) : (pulse * 0.55);
      final auraR = outerR * (1.08 + pulse * 0.28);
      canvas.drawCircle(
        center,
        auraR,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFD93D).withValues(alpha: auraAlpha.clamp(0.0, 0.85)),
              const Color(0xFFFFA800).withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: auraR)),
      );
    }

    // Soft drop shadow + chunky 3D extruded medal base
    canvas.save();
    canvas.translate(0, 4.6);
    canvas.drawPath(
      starPath,
      Paint()..color = const Color(0xFF2B241C).withValues(alpha: 0.26),
    );
    canvas.restore();

    canvas.save();
    canvas.translate(0, 3.0);
    canvas.drawPath(
      starPath,
      Paint()..color = isFull ? const Color(0xFFB36000) : const Color(0xFF636A75),
    );
    canvas.drawPath(
      starPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeJoin = StrokeJoin.round
        ..color = AppTheme.outlineDark,
    );
    canvas.restore();

    // Unfilled 3D silver-grey star body
    canvas.drawPath(
      starPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFC8CDD6), Color(0xFF9EA4AE), Color(0xFF7E8591)],
          stops: [0.0, 0.55, 1.0],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );

    // Clipped bottom-to-top golden liquid fill + 3D gloss dome
    if (fillFraction > 0.005) {
      canvas.save();
      canvas.clipPath(starPath);

      final starTop = center.dy - outerR;
      final starBottom = center.dy + outerR * 0.86;
      final fillHeight = (starBottom - starTop) * fillFraction;
      final fillTopY = starBottom - fillHeight;

      final fillRect = Rect.fromLTRB(0, fillTopY, size.width, size.height);
      canvas.drawRect(
        fillRect,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFFFF27A), Color(0xFFFFBE1A), Color(0xFFEB7D05)],
            stops: [0.0, 0.5, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(Rect.fromLTRB(0, starTop, size.width, starBottom)),
      );

      // Subtle glossy meniscus highlight along the rising fill surface
      if (fillFraction < 0.99) {
        canvas.drawLine(
          Offset(0, fillTopY + 1.0),
          Offset(size.width, fillTopY + 1.0),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.72)
            ..strokeWidth = 2.2,
        );
      }

      canvas.restore();
    }

    // Upper-left 3D glass shine highlight across star badge
    canvas.save();
    canvas.clipPath(starPath);
    canvas.drawOval(
      Rect.fromLTWH(size.width * 0.14, size.height * 0.08, size.width * 0.44, size.height * 0.22),
      Paint()..color = Colors.white.withValues(alpha: 0.34),
    );
    canvas.restore();

    // Crisp dark cartoon outline
    canvas.drawPath(
      starPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeJoin = StrokeJoin.round
        ..color = AppTheme.outlineDark,
    );

    // Impact micro-sparkles radiating out on star landing
    if (pulse > 0.04) {
      final sparkAlpha = (1.0 - (pulse - 0.5).abs() * 2.0).clamp(0.0, 1.0);
      for (int i = 0; i < 6; i++) {
        final a = i * (math.pi / 3) - math.pi / 6;
        final dist = outerR * (0.95 + pulse * 0.42);
        final pos = center + Offset(math.cos(a) * dist, math.sin(a) * dist);
        canvas.drawCircle(
          pos,
          (2.6 * (1.0 - pulse * 0.4)).clamp(1.0, 3.0),
          Paint()..color = const Color(0xFFFFE066).withValues(alpha: sparkAlpha),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarProgressBadgePainter old) =>
      old.fillFraction != fillFraction ||
      old.pulse != pulse ||
      old.isFull != isFull;
}

/// Active state of a single 3-star burst lifting off from the exact triangle
/// star positions on a completed toolbox lid and flying to the Star Badge.
class StarBurstFlight {
  final int id;
  final Offset startPos;
  final Size boxSize;
  final Offset targetPos;
  final int targetPercent;

  /// Elapsed time in seconds since this burst lifted off from the closed lid.
  double elapsed = 0.0;

  /// Tracks which of the 3 stars have already triggered their landing callback.
  final List<bool> landed = [false, false, false];

  static const double totalDuration = 0.88;
  static const List<double> starDelays = [0.0, 0.09, 0.18];
  static const double singleStarFlight = 0.66;

  StarBurstFlight({
    required this.id,
    required this.startPos,
    this.boxSize = const Size(82, 76),
    required this.targetPos,
    required this.targetPercent,
  });

  bool get isFinished => elapsed >= totalDuration;

  /// Exact initial screen center of star [i] matching its triangle position on [ToolboxLidCover].
  Offset starOrigin(int i) {
    final anchor = ToolboxLidCover.triangleAnchors[i];
    return Offset(
      startPos.dx + (anchor.dx - 0.5) * boxSize.width,
      startPos.dy + (anchor.dy - 0.5) * boxSize.height,
    );
  }

  /// Normalized flight progress (0..1) for star index [i] (0, 1, or 2).
  double starProgress(int i) {
    final t = (elapsed - starDelays[i]) / singleStarFlight;
    return t.clamp(0.0, 1.0);
  }

  /// Screen position of star [i] at normalized progress [t] (0..1).
  Offset starPosition(int i, double t) {
    // Seamless lift-off directly from the triangle spot on the closed box lid!
    final origin = starOrigin(i);
    final fanX = (i == 0 ? 0.0 : (i == 1 ? -14.0 : 14.0));
    final liftPeak = origin + Offset(fanX, -22.0);

    if (t < 0.20) {
      final p = Curves.easeOutCubic.transform((t / 0.20).clamp(0.0, 1.0));
      return Offset.lerp(origin, liftPeak, p)!;
    }

    final u = Curves.easeInOutCubic.transform(((t - 0.20) / 0.80).clamp(0.0, 1.0));
    final mid = Offset.lerp(liftPeak, targetPos, 0.48)!;
    // Graceful upward-right Bezier curve directly into top-right Star Badge
    final ctrl = Offset(
      mid.dx + (i - 1) * 14.0,
      math.min(liftPeak.dy, targetPos.dy) - 22.0 - i * 8.0,
    );
    final inv = 1.0 - u;
    return Offset(
      inv * inv * liftPeak.dx + 2 * inv * u * ctrl.dx + u * u * targetPos.dx,
      inv * inv * liftPeak.dy + 2 * inv * u * ctrl.dy + u * u * targetPos.dy,
    );
  }
}

/// Non-blocking overlay rendering all active 3-star curved flights from completed toolboxes
/// into the top-right Star Progress Badge.
class FlyingStarsOverlay extends StatelessWidget {
  final List<StarBurstFlight> flights;

  const FlyingStarsOverlay({super.key, required this.flights});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _FlyingStarsPainter(flights: flights),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _FlyingStarsPainter extends CustomPainter {
  final List<StarBurstFlight> flights;

  const _FlyingStarsPainter({required this.flights});

  @override
  void paint(Canvas canvas, Size size) {
    for (final flight in flights) {
      final baseR = math.min(flight.boxSize.width, flight.boxSize.height) * 0.195;
      const startTilts = [0.0, -0.10, 0.10];

      for (int i = 0; i < 3; i++) {
        // Before a star's staggered lift-off delay, keep it resting seamlessly at its lid origin
        // (so there is zero blink/disappearance between lid hand-off and flight!)
        final rawT = (flight.elapsed - StarBurstFlight.starDelays[i]) /
            StarBurstFlight.singleStarFlight;
        if (rawT > 1.0) continue;

        final clampedT = rawT.clamp(0.0, 1.0);
        final pos = flight.starPosition(i, clampedT);

        // Sparkle trail behind the star once flying
        if (rawT > 0.12 && rawT < 0.96) {
          for (int k = 1; k <= 3; k++) {
            final trailT = (clampedT - k * 0.055).clamp(0.0, 1.0);
            final trailPos = flight.starPosition(i, trailT);
            final trailAlpha = (0.55 - k * 0.15).clamp(0.0, 1.0);
            canvas.drawCircle(
              trailPos,
              (4.2 - k * 0.9).clamp(1.2, 4.2),
              Paint()..color = const Color(0xFFFFE47A).withValues(alpha: trailAlpha),
            );
          }
        }

        // Scale starts at exact lid star size (1.0), pulses up on lift-off, settles on landing
        double scale;
        if (rawT <= 0.0) {
          scale = 1.0;
        } else if (rawT < 0.22) {
          scale = 1.0 + math.sin((rawT / 0.22) * math.pi) * 0.16;
        } else if (rawT > 0.85) {
          final landT = ((rawT - 0.85) / 0.15).clamp(0.0, 1.0);
          scale = 1.04 - landT * 0.34;
        } else {
          scale = 1.06;
        }

        final spin = startTilts[i] + clampedT * math.pi * 1.25;
        final opacity = rawT > 0.92 ? (1.0 - (rawT - 0.92) / 0.08).clamp(0.0, 1.0) : 1.0;

        paintGlossyGoldenStar(
          canvas,
          pos,
          baseR * scale,
          rotation: spin,
          opacity: opacity,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FlyingStarsPainter old) => true;
}

/// Celebratory 100% Level Complete animation overlay shown briefly before [LevelWinDialog].
/// Displays a golden shockwave from the top-right Star Badge, rotating sunburst rays,
/// 3 bouncing victory stars, a glowing "100% COMPLETE!" ribbon, and colorful confetti.
class LevelCompleteCelebrationOverlay extends StatelessWidget {
  final Animation<double> progress;
  final Offset badgeCenter;
  final int levelNumber;
  final int starsEarned;
  final VoidCallback? onTapSkip;

  const LevelCompleteCelebrationOverlay({
    super.key,
    required this.progress,
    required this.badgeCenter,
    required this.levelNumber,
    required this.starsEarned,
    this.onTapSkip,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: onTapSkip,
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          final t = progress.value.clamp(0.0, 1.0);
          final bannerIn = Curves.elasticOut.transform(((t - 0.12) / 0.42).clamp(0.0, 1.0));
          final fadeOut = t > 0.86 ? (1.0 - (t - 0.86) / 0.14).clamp(0.0, 1.0) : 1.0;

          return Opacity(
            opacity: fadeOut,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LevelCompletePainter(
                      t: t,
                      badgeCenter: badgeCenter,
                    ),
                  ),
                ),
                // Center celebratory 100% badge & ribbon
                Center(
                  child: Transform.scale(
                    scale: (0.2 + bannerIn * 0.8).clamp(0.01, 1.25),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 3 Golden Celebration Stars fanning in an arch
                        SizedBox(
                          width: 180,
                          height: 68,
                          child: CustomPaint(
                            painter: _CelebrationStarsArchPainter(
                              t: t,
                              starsEarned: starsEarned,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Glowing "100% COMPLETE!" Ribbon
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFE259), Color(0xFFFFA726)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppTheme.outlineDark, width: 3.2),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFFB300).withValues(alpha: 0.55),
                                blurRadius: 22,
                                spreadRadius: 4,
                              ),
                              BoxShadow(
                                color: AppTheme.outlineDark.withValues(alpha: 0.35),
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              OutlinedGameText(
                                '100% COMPLETE!',
                                fontSize: 23,
                                strokeWidth: 4.5,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'LEVEL $levelNumber CLEARED',
                                style: const TextStyle(
                                  color: Color(0xFF5A3100),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CelebrationStarsArchPainter extends CustomPainter {
  final double t;
  final int starsEarned;

  const _CelebrationStarsArchPainter({
    required this.t,
    required this.starsEarned,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final positions = [
      Offset(size.width * 0.22, size.height * 0.62),
      Offset(size.width * 0.50, size.height * 0.38),
      Offset(size.width * 0.78, size.height * 0.62),
    ];
    final radii = [22.0, 29.0, 22.0];
    final delays = [0.06, 0.16, 0.26];

    for (int i = 0; i < 3; i++) {
      final earned = i < starsEarned;
      final localT = ((t - delays[i]) / 0.32).clamp(0.0, 1.0);
      if (localT <= 0.0) continue;
      final pop = Curves.elasticOut.transform(localT);
      final r = radii[i] * pop;

      if (earned) {
        paintGlossyGoldenStar(
          canvas,
          positions[i],
          r,
          rotation: (i - 1) * 0.18,
        );
      } else {
        final path = buildCartoonStarPath(positions[i], r, innerRatio: 0.52);
        canvas.drawPath(path, Paint()..color = const Color(0xFFB5BAC3));
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..color = AppTheme.outlineDark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationStarsArchPainter old) =>
      old.t != t || old.starsEarned != starsEarned;
}

class _LevelCompletePainter extends CustomPainter {
  final double t;
  final Offset badgeCenter;

  const _LevelCompletePainter({
    required this.t,
    required this.badgeCenter,
  });

  static const _confettiColors = [
    Color(0xFFFF4D6D),
    Color(0xFFFFD93D),
    Color(0xFF4CC9F0),
    Color(0xFF52E07A),
    Color(0xFFA974FF),
    Color(0xFFFF9F1C),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.46);

    // 1. Soft celebratory golden scrim
    final scrimAlpha = (math.sin(t.clamp(0.0, 1.0) * math.pi) * 0.24).clamp(0.0, 0.24);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF2B1B00).withValues(alpha: scrimAlpha),
    );

    // 2. Rotating golden sunburst rays behind center ribbon
    final rayAlpha = (math.sin(t * math.pi) * 0.45).clamp(0.0, 0.45);
    if (rayAlpha > 0.01) {
      final rayR = math.min(size.width, size.height) * 0.56;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(t * math.pi * 0.65);
      const rayCount = 12;
      final rayPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFE566).withValues(alpha: rayAlpha),
            const Color(0xFFFFB703).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: rayR));

      for (int i = 0; i < rayCount; i++) {
        final a0 = i * (2 * math.pi / rayCount);
        final a1 = a0 + (math.pi / rayCount) * 0.65;
        final path = Path()
          ..moveTo(0, 0)
          ..lineTo(math.cos(a0) * rayR, math.sin(a0) * rayR)
          ..lineTo(math.cos(a1) * rayR, math.sin(a1) * rayR)
          ..close();
        canvas.drawPath(path, rayPaint);
      }
      canvas.restore();
    }

    // 3. Expanding golden shockwave ring from the top-right 100% Star Badge
    if (t < 0.62) {
      final ringT = (t / 0.62).clamp(0.0, 1.0);
      final ringR = 18.0 + Curves.easeOutCubic.transform(ringT) * 115.0;
      canvas.drawCircle(
        badgeCenter,
        ringR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (6.0 * (1.0 - ringT)).clamp(1.0, 6.0)
          ..color = const Color(0xFFFFD93D).withValues(alpha: (1.0 - ringT) * 0.85),
      );
    }

    // 4. Deterministic celebratory confetti shower + golden sparkles
    const pieceCount = 34;
    for (int i = 0; i < pieceCount; i++) {
      final seed = (i * 1973 + 511) % 997;
      final normX = (seed % 100) / 100.0;
      final startY = -20.0 - ((seed ~/ 10) % 140).toDouble();
      final speed = 290.0 + ((seed ~/ 3) % 240).toDouble();
      final swayAmp = 14.0 + (i % 5) * 6.0;
      final swayFreq = 3.5 + (i % 4) * 1.1;

      final x = normX * size.width + math.sin(t * swayFreq + i) * swayAmp;
      final y = startY + t * speed * 1.35;
      if (y < -25 || y > size.height + 25) continue;

      final color = _confettiColors[i % _confettiColors.length];
      final rot = t * (4.0 + (i % 5)) + i;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);
      if (i % 5 == 0) {
        paintGlossyGoldenStar(canvas, Offset.zero, 6.5, opacity: 0.92);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-5, -3, 10, 6),
            const Radius.circular(2),
          ),
          Paint()..color = color.withValues(alpha: 0.92),
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _LevelCompletePainter old) =>
      old.t != t || old.badgeCenter != badgeCenter;
}
