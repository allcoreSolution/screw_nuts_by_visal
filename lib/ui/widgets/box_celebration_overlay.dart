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

/// Draws a single glossy 3D golden cartoon star with dark rim, warm gradient, and shine.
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

  // Soft drop shadow
  canvas.save();
  canvas.translate(0, radius * 0.14);
  canvas.drawPath(
    starPath,
    Paint()..color = const Color(0xFF6B3D00).withValues(alpha: 0.34 * opacity),
  );
  canvas.restore();

  // Warm golden gradient fill
  final fillPaint = Paint()
    ..shader = LinearGradient(
      colors: [
        const Color(0xFFFFF394).withValues(alpha: opacity),
        const Color(0xFFFFCA28).withValues(alpha: opacity),
        const Color(0xFFF5820B).withValues(alpha: opacity),
      ],
      stops: const [0.0, 0.48, 1.0],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius));
  canvas.drawPath(starPath, fillPaint);

  // Inner specular highlight near top-left lobe
  canvas.drawCircle(
    Offset(-radius * 0.16, -radius * 0.24),
    radius * 0.18,
    Paint()..color = Colors.white.withValues(alpha: 0.65 * opacity),
  );

  // Cartoon dark brown-gold outline
  canvas.drawPath(
    starPath,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (radius * 0.14).clamp(1.4, 3.0)
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF7A4406).withValues(alpha: opacity),
  );

  canvas.restore();
}

/// Animated 3D colored toolbox lid that drops & snaps over a full 3-screw box,
/// showing the crossed wrench & screwdriver emblem and twinkling sparkles.
class ToolboxLidCover extends StatelessWidget {
  final ScrewColor color;

  /// Normalized toolbox completion progress (0.0 -> 1.0).
  /// 0.00..0.42: lid drops/snaps down onto box
  /// 0.42..0.72: sealed bounce + sparkle flash while 3 stars pop out
  /// 0.72..1.00: closed box stays sealed while shrinking out
  final double progress;

  const ToolboxLidCover({
    super.key,
    required this.color,
    required this.progress,
  });

  /// Compute lid descent factor (0 = open above, 1 = fully closed over box).
  static double lidCloseFraction(double progress) {
    final t = (progress / 0.42).clamp(0.0, 1.0);
    return Curves.easeOutBack.transform(t).clamp(0.0, 1.08);
  }

  /// Compute impact flash intensity right as the lid seals at progress ~= 0.42.
  static double sealFlash(double progress) {
    if (progress < 0.36 || progress > 0.66) return 0.0;
    final t = ((progress - 0.36) / 0.30).clamp(0.0, 1.0);
    return math.sin(t * math.pi).clamp(0.0, 1.0);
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
        sparklePhase: p,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _ToolboxLidPainter extends CustomPainter {
  final ScrewColor color;
  final double closeT;
  final double flash;
  final double sparklePhase;

  const _ToolboxLidPainter({
    required this.color,
    required this.closeT,
    required this.flash,
    required this.sparklePhase,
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

    // Center crossed Wrench & Screwdriver emblem (matches Screenshot 2!)
    final cx = size.width * 0.5;
    final cy = size.height * 0.46;
    final emblemR = math.min(size.width, size.height) * 0.24;
    final emblemColor = Colors.white.withValues(alpha: 0.92 * lidOpacity);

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

    // 4 crisp twinkling diamond sparkles around emblem (matching Screenshot 2)
    final sparkAlpha = (0.55 + flash * 0.45) * lidOpacity;
    final sparkPositions = [
      Offset(cx - emblemR * 1.38, cy + emblemR * 0.22),
      Offset(cx + emblemR * 1.36, cy + emblemR * 0.20),
      Offset(cx - emblemR * 0.92, cy - emblemR * 0.92),
      Offset(cx + emblemR * 1.02, cy - emblemR * 0.78),
    ];
    for (int i = 0; i < sparkPositions.length; i++) {
      final pulse = 0.65 + 0.35 * math.sin((sparklePhase * 12.0) + i * 1.6);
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
      old.sparklePhase != sparklePhase;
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

    // Soft drop shadow
    canvas.save();
    canvas.translate(0, 2.2);
    canvas.drawPath(
      starPath,
      Paint()..color = const Color(0xFF2B241C).withValues(alpha: 0.30),
    );
    canvas.restore();

    // Unfilled silver-grey star body
    canvas.drawPath(
      starPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFB5BAC3), Color(0xFF8C929D)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );

    // Clipped bottom-to-top golden liquid fill (matches Screenshots 1 & 2!)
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
            colors: [Color(0xFFFFEC6E), Color(0xFFFFBE1A), Color(0xFFF28B0C)],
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
            ..color = Colors.white.withValues(alpha: 0.65)
            ..strokeWidth = 2.0,
        );
      }

      canvas.restore();
    }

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

/// Active state of a single 3-star burst flying from a completed toolbox to the Star Badge.
class StarBurstFlight {
  final int id;
  final Offset startPos;
  final Offset targetPos;
  final int targetPercent;

  /// Elapsed time in seconds since this burst launched.
  double elapsed = 0.0;

  /// Tracks which of the 3 stars have already triggered their landing callback.
  final List<bool> landed = [false, false, false];

  static const double totalDuration = 0.88;
  static const List<double> starDelays = [0.0, 0.11, 0.22];
  static const double singleStarFlight = 0.64;

  StarBurstFlight({
    required this.id,
    required this.startPos,
    required this.targetPos,
    required this.targetPercent,
  });

  bool get isFinished => elapsed >= totalDuration;

  /// Normalized flight progress (0..1) for star index [i] (0, 1, or 2).
  double starProgress(int i) {
    final t = (elapsed - starDelays[i]) / singleStarFlight;
    return t.clamp(0.0, 1.0);
  }

  /// Screen position of star [i] at normalized progress [t] (0..1).
  Offset starPosition(int i, double t) {
    // Phase 1 (0..0.24): Pop upward above the completed box with horizontal fan-out
    // Phase 2 (0.24..1.0): Curved Bezier flight right into the top-right Star Badge
    final fanX = (i - 1) * 20.0;
    final popPeak = startPos + Offset(fanX, -28.0 - (i == 1 ? 10.0 : 0.0));

    if (t < 0.24) {
      final p = Curves.easeOutBack.transform((t / 0.24).clamp(0.0, 1.0));
      return Offset.lerp(startPos + Offset(fanX * 0.3, -4.0), popPeak, p)!;
    }

    final u = Curves.easeInOutCubic.transform(((t - 0.24) / 0.76).clamp(0.0, 1.0));
    final mid = Offset.lerp(popPeak, targetPos, 0.48)!;
    // Gentle graceful upward-right curve matching Screenshot 1
    final ctrl = Offset(
      mid.dx + (i - 1) * 14.0,
      math.min(popPeak.dy, targetPos.dy) - 24.0 - i * 8.0,
    );
    final inv = 1.0 - u;
    return Offset(
      inv * inv * popPeak.dx + 2 * inv * u * ctrl.dx + u * u * targetPos.dx,
      inv * inv * popPeak.dy + 2 * inv * u * ctrl.dy + u * u * targetPos.dy,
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
      for (int i = 0; i < 3; i++) {
        final rawT = (flight.elapsed - StarBurstFlight.starDelays[i]) /
            StarBurstFlight.singleStarFlight;
        if (rawT < 0.0 || rawT > 1.0) continue;

        final pos = flight.starPosition(i, rawT);

        // Sparkle trail behind the star during flight
        if (rawT > 0.16 && rawT < 0.96) {
          for (int k = 1; k <= 3; k++) {
            final trailT = (rawT - k * 0.055).clamp(0.0, 1.0);
            final trailPos = flight.starPosition(i, trailT);
            final trailAlpha = (0.55 - k * 0.15).clamp(0.0, 1.0);
            canvas.drawCircle(
              trailPos,
              (4.2 - k * 0.9).clamp(1.2, 4.2),
              Paint()..color = const Color(0xFFFFE47A).withValues(alpha: trailAlpha),
            );
          }
        }

        // Scale: pop in quickly, full size mid-flight, shrink slightly on landing
        double scale;
        if (rawT < 0.18) {
          scale = Curves.easeOutBack.transform((rawT / 0.18).clamp(0.0, 1.0)) * 1.12;
        } else if (rawT > 0.85) {
          final landT = ((rawT - 0.85) / 0.15).clamp(0.0, 1.0);
          scale = 1.05 - landT * 0.35;
        } else {
          scale = 1.08;
        }

        final spin = (i - 1) * 0.25 + rawT * math.pi * 1.35;
        final opacity = rawT > 0.92 ? (1.0 - (rawT - 0.92) / 0.08).clamp(0.0, 1.0) : 1.0;

        paintGlossyGoldenStar(
          canvas,
          pos,
          14.5 * scale,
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
